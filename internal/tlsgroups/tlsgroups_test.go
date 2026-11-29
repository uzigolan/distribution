package tlsgroups

import (
	"crypto/tls"
	"reflect"
	"testing"
)

func TestParse(t *testing.T) {
	tests := []struct {
		name  string
		input []string
		want  []tls.CurveID
		err   bool
	}{
		{name: "default"},
		{name: "valid", input: []string{" x25519 ", "P256", "X25519MLKEM768"}, want: []tls.CurveID{tls.X25519, tls.CurveP256, tls.X25519MLKEM768}},
		{name: "unknown", input: []string{"P256", "invalid"}, err: true},
		{name: "empty entry", input: []string{"P256", ""}, err: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := Parse(tt.input)
			if (err != nil) != tt.err || !reflect.DeepEqual(got, tt.want) {
				t.Fatalf("Parse(%v) = %v, %v; want %v, error %v", tt.input, got, err, tt.want, tt.err)
			}
		})
	}
}
