#!/bin/bash
# Deploy vouchbook/v1 then humanpoll/v1 with the "vouchbook" gnokey key. Asks for the key password once, without showing it.
# Usage (from PowerShell): wsl -d Ubuntu --cd <this folder> -- bash ./deploy.sh testnet|mainnet [packages]
cd "$(dirname "$0")"
ADDR=g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem
case "$1" in
  testnet) CHAIN=onyx-1;     RPC=https://rpc.onyx.testnets.gno.land:443 ;;
  mainnet) CHAIN=gnoland-1;  RPC=https://rpc.gno.land:443 ;;
  *) echo "usage: deploy.sh testnet|mainnet [packages]"; exit 1 ;;
esac
GNOKEY=$HOME/zb-tools/bin/gnokey
# Read once with echo off; the password stays in this shell's memory and reaches gnokey on stdin only.
read -r -s -p "Nhập mật khẩu ví (sẽ không hiện): " PASS; echo
PKGS="${2:-vouchbook humanpoll}"
for P in $PKGS; do
  echo "== deploying gno.land/r/$ADDR/$P/v1 to $CHAIN =="
  for try in 1 2 3; do # the testnet RPC sometimes times out before sending; retrying is safe then
    printf '%s\n' "$PASS" | $GNOKEY maketx addpkg -pkgpath "gno.land/r/$ADDR/$P/v1" -pkgdir "./$P" \
      -gas-fee 30000ugnot -gas-wanted 30000000 -max-deposit 100000000ugnot \
      -chainid "$CHAIN" -remote "$RPC" -insecure-password-stdin vouchbook 2>&1 | tee /tmp/zb-deploy.log
    grep -q "^OK!" /tmp/zb-deploy.log && break
    grep -qE "deadline exceeded|unable to send request" /tmp/zb-deploy.log || exit 1
    [ $try = 3 ] && exit 1
    echo "RPC chậm, thử lại sau 15 giây ($try/3)..."; sleep 15
  done
  sleep 10 # let the block commit so the next tx gets the new account sequence
done
echo "Xong. Mở: https://$( [ "$1" = mainnet ] && echo gno.land || echo onyx.testnets.gno.land )/r/$ADDR/vouchbook/v1"
