// PKGPATH: gno.land/r/test/z_7_farm
package z_7_farm

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/ufmt/v0"
	"gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v1"
)

const owner = address("g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem")

// A farm of 30 bots, each vouching for 3 others, plus one real human who is fooled
// into vouching for a bot. One trusted vouch is not enough, so the farm stays at zero.
func init(cur realm) {
	n := 30
	bots := make([]address, n)
	for i := range bots {
		bots[i] = testutils.TestAddress(ufmt.Sprintf("bot%d", i))
	}
	for i, b := range bots {
		testing.SetRealm(testing.NewUserRealm(b))
		for j := 1; j <= 3; j++ {
			vouchbook.Vouch(cross(cur), bots[(i+j)%n])
		}
	}
	testing.SetRealm(testing.NewUserRealm(owner))
	vouchbook.Vouch(cross(cur), bots[0])
	trusted := 0
	for _, b := range bots {
		if vouchbook.IsTrusted(b) {
			trusted++
		}
	}
	println("trusted bots:", trusted, "of", n)
}

func main() {}

// Output:
// trusted bots: 0 of 30
