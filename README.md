# Vouchbook

A human web of trust on Gno.land. Bots are cheap; people who vouch for each other are not.

- `Vouch(addr)` / `Unvouch(addr)`: a person vouches for another address. Each address has 3 vouches to give and cannot vouch for itself. Realms and scripts cannot vouch.
- Trust flows only from a few **seed** addresses. You are **trusted** when 2 trusted people vouch for you, so a ring of new accounts vouching for each other never becomes trusted.
- Any realm can use it: `vouchbook.IsTrusted(addr)`, `vouchbook.Hops(addr)`, `vouchbook.Vouchers(addr)`.
- `humanpoll` is a small example: a poll only trusted people can vote in.

Pages in gnoweb: `/r/<ns>/vouchbook` (home) and `/r/<ns>/vouchbook:<g1 address>` (lookup).

## Develop

Gno tools need Linux or WSL. On Windows: `wsl -d Ubuntu -- bash ./wsl-gno.sh gno test ./vouchbook/ ./humanpoll/` (the script builds gno from github.com/gnolang/gno the first time).

Made by the ZeroBots developer (zerobots.network, contact@zerobots.network). Not affiliated with or endorsed by Gno.land.
