# Vouchbook

A human web of trust on Gno.land. Bots are cheap; people who vouch for each other are not.

![Vouchbook web app](.github/screenshot.png)

- `Vouch(addr)` / `Unvouch(addr)`: a person vouches for another address. Each address has 3 vouches to give and cannot vouch for itself. Realms and scripts cannot vouch.
- Trust flows only from a few **seed** addresses. You are **trusted** when 2 trusted people vouch for you, so a ring of new accounts vouching for each other never becomes trusted.
- Trust stops **4 steps** from a seed (`MaxHops`), so even humans who collude can only lift a small, bounded group (tested: 12 bots at most from 2 colluding seeds, `z_9_collusion`).
- The admin role (adding or removing seeds) can move to a fresh key with `SetOwner(addr)`; `Owner()` shows who holds it.
- Any realm can use it: `vouchbook.IsTrusted(addr)`, `vouchbook.Hops(addr)`, `vouchbook.Vouchers(addr)`.
- `humanpoll` is a small example: a poll only trusted people can vote in.

## Live

- Web app: https://vouchbook.zerobots.network/ (live data from the chain; snapshot fallback updated by a GitHub Action)
- Demo video (1:47): https://youtu.be/ASIN4c9AICI
- Demo mode: https://vouchbook.zerobots.network/?demo=1 simulates a network in your browser (not real users, nothing on chain)
- Testnet (onyx-1): https://onyx.testnets.gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v3 and https://onyx.testnets.gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/humanpoll/v3
- Mainnet (gnoland-1): https://gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v3 and https://gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/humanpoll/v3

Pages in gnoweb: `/r/<ns>/vouchbook` (home) and `/r/<ns>/vouchbook:<g1 address>` (lookup).

## Deploy

`bash ./deploy.sh testnet|mainnet [version] [packages]` signs with the local gnokey key named `vouchbook` (gnokey asks for its password). `NEW_OWNER=g1...` hands the admin role to that address right after deploy; `DEMO=1` (testnet only) adds the labelled demo accounts.

## Develop

Gno tools need Linux or WSL. On Windows: `wsl -d Ubuntu -- bash ./wsl-gno.sh gno test ./vouchbook/ ./humanpoll/` (the script builds gno from github.com/gnolang/gno the first time).

Made by the ZeroBots developer (zerobots.network, contact@zerobots.network). Not affiliated with or endorsed by Gno.land.
