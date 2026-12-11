// PKGPATH: gno.land/r/test/z_1_vote
package z_1_vote

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/r/zerobots/humanpoll"
	"gno.land/r/zerobots/vouchbook"
)

func init(cur realm) {
	s1, s2, alice := testutils.TestAddress("seed1"), testutils.TestAddress("seed2"), testutils.TestAddress("alice")
	testing.SetRealm(testing.NewUserRealm(address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5")))
	vouchbook.AddSeed(cross(cur), s1)
	vouchbook.AddSeed(cross(cur), s2)
	testing.SetRealm(testing.NewUserRealm(s1))
	vouchbook.Vouch(cross(cur), alice)
	humanpoll.Vote(cross(cur), true)
	testing.SetRealm(testing.NewUserRealm(s2))
	vouchbook.Vouch(cross(cur), alice)
	testing.SetRealm(testing.NewUserRealm(alice))
	humanpoll.Vote(cross(cur), false)
}

func main() {
	println(humanpoll.Render(""))
}

// Output:
// # Human poll
//
// **Should Gno.land apps check for real humans before airdrops?**
//
// - Yes: 1
// - No: 1
//
// Only addresses trusted in [Vouchbook](/r/zerobots/vouchbook) can vote, one vote each. Call `Vote(true)` or `Vote(false)`.
