// PKGPATH: gno.land/r/test/z_6_cascade
package z_6_cascade

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/r/g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem/vouchbook/v1"
)

const owner = address("g1mjtxc6tke0jftdpymc2m74ecjhqs5a27676aem")

// Removing a seed takes away every trust that only flowed through it.
func init(cur realm) {
	s1, a, b, c := testutils.TestAddress("s1"), testutils.TestAddress("a"), testutils.TestAddress("b"), testutils.TestAddress("c")
	testing.SetRealm(testing.NewUserRealm(owner))
	vouchbook.AddSeed(cross(cur), s1)
	testing.SetRealm(testing.NewUserRealm(owner))
	vouchbook.Vouch(cross(cur), a)
	testing.SetRealm(testing.NewUserRealm(s1))
	vouchbook.Vouch(cross(cur), a)
	vouchbook.Vouch(cross(cur), b)
	testing.SetRealm(testing.NewUserRealm(a))
	vouchbook.Vouch(cross(cur), b)
	vouchbook.Vouch(cross(cur), c)
	testing.SetRealm(testing.NewUserRealm(b))
	vouchbook.Vouch(cross(cur), c)
	println("before:", vouchbook.IsTrusted(a), vouchbook.IsTrusted(b), vouchbook.IsTrusted(c), vouchbook.Hops(c))
	testing.SetRealm(testing.NewUserRealm(owner))
	vouchbook.RemoveSeed(cross(cur), s1)
	println("after removing seed s1:", vouchbook.IsTrusted(s1), vouchbook.IsTrusted(a), vouchbook.IsTrusted(b), vouchbook.IsTrusted(c))
}

func main() {}

// Output:
// before: true true true 3
// after removing seed s1: false false false false
