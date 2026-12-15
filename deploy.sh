#!/bin/bash
# Deploy vouchbook/<V> then humanpoll/<V> with the "vouchbook" gnokey key. Asks for the key password once, without showing it.
# Usage (from PowerShell): wsl -d Ubuntu --cd <this folder> -- bash ./deploy.sh testnet|mainnet [version] [packages]
# Optional: NEW_OWNER=g1... moves the admin role to that address after deploy.
# Optional: DEMO=1 also funds the testnet demo accounts listed in demo.txt and adds the demo seed (testnet only).
cd "$(dirname "$0")"
ADDR=g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem
case "$1" in
  testnet) CHAIN=onyx-1;     RPC=https://rpc.onyx.testnets.gno.land:443; WEB=https://onyx.testnets.gno.land ;;
  mainnet) CHAIN=gnoland-1;  RPC=https://rpc.gno.land:443; WEB=https://gno.land ;;
  *) echo "usage: deploy.sh testnet|mainnet [version] [packages]"; exit 1 ;;
esac
V=${2:-v2}; PKGS="${3:-vouchbook humanpoll}"
GNOKEY=$HOME/zb-tools/bin/gnokey
# Build a copy whose paths say $V (the source says v1).
B=$(mktemp -d); cp -r vouchbook humanpoll "$B"/
sed -i "s#/vouchbook/v1#/vouchbook/$V#g; s#/humanpoll/v1#/humanpoll/$V#g" "$B"/*/gnomod.toml "$B"/humanpoll/*.gno
sed -i "s#^const Version = \"v1\"#const Version = \"$V\"#" "$B"/vouchbook/render.gno
rm -rf "$B"/*/filetests
# Read once with echo off; the password stays in this shell's memory and reaches gnokey on stdin only.
GP=$($GNOKEY query auth/gasprice -remote "$RPC" 2>/dev/null)
GAS_PER=$(echo "$GP" | grep -o '"gas": "[0-9]*"' | grep -o '[0-9]*'); PRICE=$(echo "$GP" | grep -o '"price": "[0-9]*' | grep -o '[0-9]*$')
GAS_PER=${GAS_PER:-1000}; PRICE=${PRICE:-1}; echo "Giá gas hiện tại: ${PRICE}ugnot / ${GAS_PER} gas"
read -r -s -p "Nhập mật khẩu ví (sẽ không hiện): " PASS; echo
# tx <description> <gnokey maketx args…>: retries when the testnet RPC times out (nothing is sent then).
tx() {
  local what=$1; shift
  local gw; gw=$(printf '%s\n' "$@" | grep -A1 -- '^-gas-wanted$' | tail -1)
  FEE=$(( (gw / GAS_PER) * PRICE * 2 + 1000 ))
  [ -n "$CHECK" ] && live "$CHECK" && { echo "== $CHECK đã có trên chain, bỏ qua =="; return 0; }
  echo "== $what =="
  for try in $(seq 1 12); do
    printf '%s\n' "$PASS" | $GNOKEY maketx "$@" -gas-fee ${FEE}ugnot -chainid "$CHAIN" -remote "$RPC" -insecure-password-stdin vouchbook 2>&1 | tee /tmp/zb-deploy.log | grep -E "^OK!|Error|Data:|already exists" | head -3
    grep -q "^OK!" /tmp/zb-deploy.log && { sleep 8; return 0; }
    [ -n "$CHECK" ] && grep -qiE "already exists|package already" /tmp/zb-deploy.log && { echo "Đã có trên chain."; return 0; }
    [ -n "$CHECK" ] && sleep 8 && live "$CHECK" && { echo "Đã lên chain."; return 0; }
    if grep -q "insufficient fee" /tmp/zb-deploy.log; then FEE=$((FEE * 2)); echo "Phí thấp, tăng phí lên ${FEE}ugnot và thử lại..."; continue; fi
    grep -qE "deadline exceeded|unable to send request|signature verification|status code|EOF|connection reset" /tmp/zb-deploy.log || return 1
    echo "RPC chậm, thử lại sau 10 giây ($try/12)..."; sleep 10
  done
  return 1
}
# On chain? Asks the RPC (3 tries), then the gnoweb page, because the testnet RPC often times out.
live() {
  for i in 1 2 3; do
    out=$($GNOKEY query vm/qpkgmeta_json -data "$1" -remote "$RPC" 2>/dev/null)
    echo "$out" | grep -q '"status":"\(live\|inert\)"' && return 0
    echo "$out" | grep -q '"status":"absent"' && break
    sleep 3
  done
  [ "$(curl -s -m 20 -o /dev/null -w '%{http_code}' "$WEB${1#gno.land}")" = 200 ]
}
for P in $PKGS; do
  # A timed-out broadcast may still land: skip a package that is already on chain.
  if live "gno.land/r/$ADDR/$P/$V"; then echo "== $P/$V đã có trên chain, bỏ qua =="; continue; fi
  CHECK="gno.land/r/$ADDR/$P/$V" tx "deploy gno.land/r/$ADDR/$P/$V on $CHAIN" addpkg -pkgpath "gno.land/r/$ADDR/$P/$V" -pkgdir "$B/$P" \
     -gas-wanted 40000000 -max-deposit 100000000ugnot || { echo "Dừng: deploy $P lỗi."; exit 1; }
done
# Optional: NEW_OWNER=g1... hands the admin role to a fresh key right after deploy.
if [ -n "$NEW_OWNER" ]; then
  tx "SetOwner $NEW_OWNER" call -pkgpath "gno.land/r/$ADDR/vouchbook/$V" -func SetOwner -args "$NEW_OWNER" -gas-wanted 20000000 -max-deposit 10000000ugnot || echo "SetOwner lỗi: chạy lại với NEW_OWNER."
fi
if [ "$DEMO" = 1 ] && [ "$1" = testnet ]; then
  while read -r name addr role; do
    [ -z "$addr" ] && continue
    tx "send 3 GNOT to demo $name" send -send 3000000ugnot -to "$addr" -gas-wanted 2000000 || true
    [ "$role" = seed ] && tx "add seed $name" call -pkgpath "gno.land/r/$ADDR/vouchbook/$V" -func AddSeed -args "$addr" -gas-wanted 20000000 -max-deposit 10000000ugnot || true
    [ "$role" = owner-vouch ] && tx "vouch for $name" call -pkgpath "gno.land/r/$ADDR/vouchbook/$V" -func Vouch -args "$addr" -gas-wanted 20000000 -max-deposit 10000000ugnot || true
  done < demo.txt
fi
rm -rf "$B"
echo "Xong. Mở: https://$( [ "$1" = mainnet ] && echo gno.land || echo onyx.testnets.gno.land )/r/$ADDR/vouchbook/$V"
