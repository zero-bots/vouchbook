// PKGPATH: gno.land/r/test/z_9_collusion
package z_9_collusion

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/ufmt/v0"
	"gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v1"
)

const deployer = address("g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem")

// Two seeds collude: each layer of 2 trusted accounts can make 3 bots trusted, and the
// bots keep recruiting. MaxHops stops the chain, so the farm stays small and bounded.
func init(cur realm) {
	alice := testutils.TestAddress("alice")
	testing.SetRealm(testing.NewUserRealm(deployer))
	vouchbook.AddSeed(cross(cur), alice)
	layer := []address{deployer, alice}
	n := 0
	for depth := 1; depth <= 8; depth++ {
		var next []address
		for i := 0; i < 3; i++ {
			next = append(next, testutils.TestAddress(ufmt.Sprintf("bot%d_%d", depth, i)))
		}
		for _, v := range layer[:2] {
			testing.SetRealm(testing.NewUserRealm(v))
			for _, b := range next {
				vouchbook.Vouch(cross(cur), b)
			}
		}
		for _, b := range next {
			if vouchbook.IsTrusted(b) {
				n++
			}
		}
		layer = next
	}
	println("trusted bots:", n, "max hop:", vouchbook.MaxHops)
}

func main() {}

// Output:
// trusted bots: 12 max hop: 4
