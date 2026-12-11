// PKGPATH: gno.land/r/test/z_5_realm
package z_5_realm

import (
	"gno.land/p/nt/testutils/v0"
	"gno.land/r/zerobots/vouchbook"
)

// A realm (not a person) tries to vouch.
func main(cur realm) {
	vouchbook.Vouch(cross(cur), testutils.TestAddress("alice"))
}

// Error:
// only people can vouch, not realms or scripts
