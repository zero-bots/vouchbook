[IMG:cover.png]

## Live links

| | |
|---|---|
| **Mainnet (gnoland-1)** | coming before 18 Dec (link here) |
| **Web app** | https://vouchbook.zerobots.network |
| **Vouchbook realm (testnet v3)** | https://onyx.testnets.gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v3 |
| **Human poll realm (testnet v3)** | https://onyx.testnets.gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/humanpoll/v3 |
| **Vouchbook realm (mainnet v3)** | https://gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v3 |
| **Human poll realm (mainnet v3)** | https://gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/humanpoll/v3 |
| **Demo mode** | https://vouchbook.zerobots.network/?demo=1 (simulated, not real users) |
| **Source (MIT)** | https://github.com/zero-bots/vouchbook |
| **Video (1:47)** | https://youtu.be/ASIN4c9AICI |

## Try it in 1 minute

1. Open the **web app** and paste any `g1…` address or `@username` into **Check an address**. You'll see whether it is trusted, how many hops it is from a seed, and who vouched for it.
2. Open the **realm page** on gnoweb. The realm renders its own home page: live stats, the rules, a vouch form and the latest vouches.
3. To vouch, click **Vouch for a human**: gnoweb gives you the ready `Vouch(addr)` call to sign with your Gno wallet or gnokey (one transaction).
4. Try the **human poll**. If your address is not trusted, the realm refuses your vote, just as it refuses a bot.
5. Open **Demo mode** to watch trust spread through 36 simulated people while a 6-wallet bot ring stays at zero.

## The problem

Airdrops, polls and community rewards on every chain get farmed by bot wallets. One wallet costs nothing; a thousand cost almost nothing more. Proof-of-humanity services are off-chain, closed, or ask for personal data. Gno.land apps need a simple, open, on-chain answer to one question: **is this a human?**

## How it works

[IMG:how.png]

- **Vouch.** A person calls `Vouch(addr)` for someone they know is real. Each address has **3 vouches** to give. You can't vouch for yourself, and realms or scripts can't vouch: only direct user calls count.
- **Seeds.** Trust starts at a few seed addresses.
- **2 trusted vouches = trusted.** You become trusted when 2 trusted people vouch for you. Your distance from the nearest seed is your hop count.
- **Take it back.** `Unvouch(addr)` removes a vouch, and trust is recomputed. When a bad actor loses trust, everything that depended only on them loses it too.
- **Events.** Every change emits a `Trusted` or `Untrusted` event, so indexers and other apps can follow it.

[IMG:realm-page.png]

## Why bot farms lose

Trust only flows **out of the seeds**. A ring of fresh accounts vouching for each other never touches a seed, so it stays at zero however big it gets: 10 bots or 10,000. To fake trust you need 2 real, trusted people to vouch for each fake account. Each person has only 3 vouches, and those vouches are public and can be withdrawn.

## Built to be imported

Any realm can ask Vouchbook with one call:

```go
import "gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v3"

func Claim(cur realm) {
    who := cur.Previous().Address()
    if !vouchbook.IsTrusted(who) {
        panic("ask 2 trusted people to vouch for you first")
    }
    // ... give the airdrop, count the vote, unlock the faucet
}
```

`IsTrusted(addr)`, `Hops(addr)` and `Vouchers(addr)` are public. `humanpoll` is the working example: a poll where only trusted addresses can vote, one vote each.

[IMG:poll-realm.png]

## Tested against attacks

[IMG:tests.png]

9 filetests run on the Gno VM:

| Attack or rule | Result |
|---|---|
| Ring of bots vouching for each other | 0 trusted |
| Farm of 30 bots, each vouching for 3 others, plus 1 real human fooled into vouching for a bot | 0 of 30 trusted |
| 2 trusted vouches | trusted |
| Seed removed | everything built only on it loses trust |
| 4th vouch, self-vouch, realm or script vouch, non-owner adding a seed | rejected |
| Poll vote from an untrusted address | rejected |

## The web app

[IMG:webapp-live.png]

https://vouchbook.zerobots.network reads the chain directly: the trust graph, stats, an address check, the poll, and one-click links to vouch. The default **Live** view shows only real on-chain numbers. The data is still small because the network is new.

## Demo mode

[IMG:webapp-demo.png]

The **Demo** switch simulates 12 seeds, 36 people and a 6-wallet bot ring **in your browser**, using the realm's own rules. It is labelled "Not real users" on every screen and writes nothing on chain.

## Known limits

- Seeds are set by the realm owner today. Seeding from verified communities is next.
- Trust is fully recomputed on each change. That is fine at today's size; incremental recompute is planned for large graphs.
- A real person can still vouch for a bot. The limit of 3 public vouches, `Unvouch`, and the cascade make that costly and reversible.

## Roadmap

- Seed from verified humans in ZeroBots (zerobots.network, an anti-bot quest platform).
- Incremental recompute for large graphs.
- More consumer realms: an airdrop claim gate and a faucet gate.
- Mainnet deploy (before 18 Dec).

## Links

- Web app: https://vouchbook.zerobots.network
- Source (MIT): https://github.com/zero-bots/vouchbook
- Video: https://youtu.be/ASIN4c9AICI
- Contact: contact@zerobots.network

Made by the ZeroBots developer. Not affiliated with or endorsed by Gno.land.
