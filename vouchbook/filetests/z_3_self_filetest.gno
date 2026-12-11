// PKGPATH: gno.land/r/test/z_3_self
package z_3_self

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/r/zerobots/vouchbook"
)

func init(cur realm) {
	a := testutils.TestAddress("alice")
	testing.SetRealm(testing.NewUserRealm(a))
	vouchbook.Vouch(cross(cur), a)
}

func main() {}

// Error:
// you cannot vouch for yourself
