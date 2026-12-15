#!/bin/bash
# Testnet demo activity from throwaway demo keys (keyring ~/.config/zb-demo, never the deploy key).
G=$HOME/zb-tools/bin/gnokey; H=$HOME/.config/zb-demo; P=$(cat $H/.pw)
V=${1:-v2}; R=gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem
addr() { $G list -home $H | grep " $1 " | grep -o 'g1[0-9a-z]*' | head -1; }
call() { # who pkg func [arg]
  for try in $(seq 1 12); do
    printf '%s\n' "$P" | $G maketx call -pkgpath "$R/$2/$V" -func $3 ${4:+-args $4} -gas-fee 30000ugnot -gas-wanted 20000000 -max-deposit 10000000ugnot \
      -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 -insecure-password-stdin -home $H $1 > /tmp/zb-demo.log 2>&1
    if grep -q "^OK!" /tmp/zb-demo.log; then echo "OK   $1 $3 $4"; sleep 6; return; fi
    if grep -qE "deadline exceeded|unable to send|signature verification" /tmp/zb-demo.log; then sleep 15; continue; fi
    echo "FAIL $1 $3 $4: $(grep -m1 -oE 'Data: .*|panic.*|not trusted[^"]*' /tmp/zb-demo.log)"; return
  done
}
call alice vouchbook Vouch $(addr bob)
call alice vouchbook Vouch $(addr carol)
call bob vouchbook Vouch $(addr dave)
call carol vouchbook Vouch $(addr dave)
call bot1 vouchbook Vouch $(addr bot2)
call bot2 vouchbook Vouch $(addr bot3)
call bot3 vouchbook Vouch $(addr bot1)
call bot1 vouchbook Vouch $(addr bot3)
call bot2 vouchbook Vouch $(addr bot1)
call bot3 vouchbook Vouch $(addr bot2)
call bob humanpoll Vote true
call carol humanpoll Vote true
call dave humanpoll Vote false
call bot1 humanpoll Vote true
