package tlsgroups

import (
	"crypto/tls"
	"fmt"
	"strings"
)

// Parse parses the supported TLS key exchange groups. An empty list uses Go defaults.
func Parse(names []string) ([]tls.CurveID, error) {
	if len(names) == 0 {
		return nil, nil
	}
	groups := map[string]tls.CurveID{
		"X25519":             tls.X25519,
		"P256":               tls.CurveP256,
		"P384":               tls.CurveP384,
		"P521":               tls.CurveP521,
		"X25519MLKEM768":     tls.X25519MLKEM768,
		"SECP256R1MLKEM768":  tls.SecP256r1MLKEM768,
		"SECP384R1MLKEM1024": tls.SecP384r1MLKEM1024,
	}
	result := make([]tls.CurveID, 0, len(names))
	for _, name := range names {
		group, ok := groups[strings.ToUpper(strings.TrimSpace(name))]
		if !ok {
			return nil, fmt.Errorf("unknown TLS key exchange group %q", name)
		}
		result = append(result, group)
	}
	return result, nil
}
