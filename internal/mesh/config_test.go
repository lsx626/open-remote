// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar (no-TUN EasyTier integration).

package mesh

import (
	"reflect"
	"testing"
)

func TestBuildArgsAlwaysEnforcesNoTun(t *testing.T) {
	cfg := Config{
		NetworkName:   "my-home-lan",
		NetworkSecret: "s3cr3t",
		DHCP:          true,
		Socks5Port:    10808,
		PortForwards:  []string{"tcp://127.0.0.1:42999/10.126.126.2:42999"},
	}
	got, err := cfg.BuildArgs()
	if err != nil {
		t.Fatalf("BuildArgs failed: %v", err)
	}
	want := []string{
		"--no-tun",
		"--network-name", "my-home-lan",
		"--network-secret", "s3cr3t",
		"--dhcp",
		"--peers", DefaultPublicPeer,
		"--socks5", "10808",
		"--port-forward", "tcp://127.0.0.1:42999/10.126.126.2:42999",
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("BuildArgs mismatch:\n got: %v\nwant: %v", got, want)
	}
}

func TestValidateRejectsInvalidConfigs(t *testing.T) {
	cases := []struct {
		name string
		cfg  Config
	}{
		{"empty network", Config{}},
		{"both ipv4 and dhcp", Config{NetworkName: "net", IPv4: "10.126.126.1/24", DHCP: true}},
		{"bad socks5 port", Config{NetworkName: "net", Socks5Port: 70000}},
		{"bad peer url", Config{NetworkName: "net", Peers: []string{"public.easytier.top:11010"}}},
		{"bad port forward", Config{NetworkName: "net", PortForwards: []string{"http://127.0.0.1:80/10.0.0.2:80"}}},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			if err := tc.cfg.Validate(); err == nil {
				t.Fatalf("expected error for %s, got nil", tc.name)
			}
		})
	}
}
