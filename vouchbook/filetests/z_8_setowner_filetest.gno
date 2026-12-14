// PKGPATH: gno.land/r/test/z_8_setowner
package z_8_setowner

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v1"
)

const deployer = address("g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem")

// The owner hands admin to a fresh key; the old key loses it.
func init(cur realm) {
	fresh := testutils.TestAddress("fresh")
	alice := testutils.TestAddress("alice")
	testing.SetRealm(testing.NewUserRealm(deployer))
	vouchbook.SetOwner(cross(cur), fresh)
	println("owner is fresh:", vouchbook.Owner() == fresh)
	testing.SetRealm(testing.NewUserRealm(fresh))
	vouchbook.AddSeed(cross(cur), alice)
	println("alice trusted:", vouchbook.IsTrusted(alice))
	testing.SetRealm(testing.NewUserRealm(deployer))
	vouchbook.AddSeed(cross(cur), testutils.TestAddress("mallory"))
}

func main() {}

// Output:
// owner is fresh: true
// alice trusted: true

// Error:
// owner only
