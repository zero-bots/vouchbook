# <gno-icon name="shield-check" /> Vouchbook

## Bots are cheap. Humans who vouch for each other are not.

An on-chain **web of trust** for Gno.land. Real people vouch for real people, and any realm can ask one question before an airdrop, a vote or a reward: **is this a human?**

<gno-button href="#vouch-for-a-human" label="Vouch for a human" />
<gno-button href="#build-on-it" label="Use it in your realm" variant="outline" />

---

<gno-columns>
<gno-frame>

### <gno-icon name="users" /> 1

**Trusted humans**

</gno-frame>
<gno-columns-sep>
<gno-frame>

### <gno-icon name="lightning" /> 0

**Vouches made**

</gno-frame>
<gno-columns-sep>
<gno-frame>

### <gno-icon name="shield" /> 1

**Seeds of trust**

</gno-frame>
</gno-columns>

## <gno-icon name="rocket" /> How it works

<gno-columns>

**1. Seeds start it**

A few addresses already known to be human are the roots of trust.

<gno-columns-sep>

**2. Humans vouch**

Each person has **3** vouches to give. You can't vouch for yourself, and bots or scripts can't vouch at all.

<gno-columns-sep>

**3. Trust spreads**

**2** trusted vouches make you trusted, up to **4** steps from a seed. Take a vouch back and the trust that depended on it falls away.

</gno-columns>

> [!TIP] Why bot farms lose
> A ring of 1,000 fresh wallets vouching for each other stays at **zero** trust. Trust only flows from the seeds, so fake accounts have nothing to grow from.

## <gno-icon name="check-circle" /> Vouch for a human

Only vouch for people you actually know. Your vouches are public.

<gno-form exec="Vouch">
  <gno-input name="addr" type="text" placeholder="g1… address of a real person you know" />
</gno-form>

## <gno-icon name="search" /> Check an address

<gno-form path="check">
  <gno-input name="addr" type="text" placeholder="g1… address or @username" />
</gno-form>

## <gno-icon name="trophy" /> Top vouchers

People who brought the most trusted humans in.

_No one yet. Vouch for someone you know and top the board._

## <gno-icon name="clock" /> Latest vouches

_No vouches yet. Be the first!_

## <gno-icon name="code-outline" /> Build on it

Gate any action to likely humans with one import:

```go
import "gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v3"

if !vouchbook.IsTrusted(caller) {
    panic("humans only")
}
```

Also available: `Hops(addr)` (distance from a seed) and `Vouchers(addr)`.

<gno-columns>
<gno-frame>

**[<gno-icon name="chart-bar" /> Human poll](/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/humanpoll/v3)**

A live poll only trusted humans can vote in. Built on Vouchbook.

</gno-frame>
<gno-columns-sep>
<gno-frame>

**[<gno-icon name="code" /> Source code](https://github.com/zero-bots/vouchbook)**

Open source, tested with filetests. Made by the ZeroBots developer.

</gno-frame>
</gno-columns>
