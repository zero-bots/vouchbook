#!/bin/bash
# Deploy vouchbook then humanpoll with the "vouchbook" gnokey key. Asks for the key password for each package.
# Usage (from PowerShell): wsl -d Ubuntu --cd <this folder> -- bash ./deploy.sh testnet|mainnet [packages]
set -e
cd "$(dirname "$0")"
ADDR=g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem
case "$1" in
  testnet) CHAIN=onyx-1;     RPC=https://rpc.onyx.testnets.gno.land:443 ;;
  mainnet) CHAIN=gnoland-1;  RPC=https://rpc.gno.land:443 ;;
  *) echo "usage: deploy.sh testnet|mainnet"; exit 1 ;;
esac
GNOKEY=$HOME/zb-tools/bin/gnokey
PKGS="${2:-vouchbook humanpoll}"
for P in $PKGS; do
  echo "== deploying gno.land/r/$ADDR/$P to $CHAIN =="
  $GNOKEY maketx addpkg -pkgpath "gno.land/r/$ADDR/$P" -pkgdir "./$P" \
    -gas-fee 30000ugnot -gas-wanted 30000000 -max-deposit 100000000ugnot \
    -chainid "$CHAIN" -remote "$RPC" vouchbook
  sleep 10 # let the block commit so the next tx gets the new account sequence
done
echo "Done. Open: https://$( [ "$1" = mainnet ] && echo gno.land || echo onyx.testnets.gno.land )/r/$ADDR/vouchbook"
