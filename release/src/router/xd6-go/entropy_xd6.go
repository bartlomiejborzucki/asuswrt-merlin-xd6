// The Makefile copies this file into crypto/internal/fips140/drbg of the
// downloaded Go tree, where it replaces entropy_fips140.go and its 32 MB
// scratch buffer. Only FIPS 140-3 mode calls getEntropy.

package drbg

func getEntropy() *[SeedSize]byte {
	panic("FIPS 140-3 entropy generation is not built into the XD6 firmware")
}
