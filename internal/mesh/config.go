// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar (no-TUN EasyTier integration).

package mesh

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
)

// DefaultPublicPeer is used when no custom peer URL is supplied.
const DefaultPublicPeer = "tcp://public.easytier.top:11010"

// Config describes how open-remote launches the bundled easytier-core sidecar.
// No-TUN mode is always enforced so it never installs a virtual network adapter
// or conflicts with proxy tools such as v2rayN / v2rayNG.
type Config struct {
	BinaryPath      string   `json:"binary_path,omitempty"`
	NetworkName     string   `json:"network_name"`
	NetworkSecret   string   `json:"network_secret,omitempty"`
	Peers           []string `json:"peers,omitempty"`
	IPv4            string   `json:"ipv4,omitempty"`
	DHCP            bool     `json:"dhcp,omitempty"`
	Socks5Port      int      `json:"socks5_port,omitempty"`
	PortForwards    []string `json:"port_forwards,omitempty"`
	DefaultProtocol string   `json:"default_protocol,omitempty"`
	Hostname        string   `json:"hostname,omitempty"`
}

// LoadConfig reads a JSON config file from path.
func LoadConfig(path string) (Config, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return Config{}, err
	}
	var cfg Config
	if err := json.Unmarshal(data, &cfg); err != nil {
		return Config{}, fmt.Errorf("invalid mesh config JSON: %w", err)
	}
	return cfg, nil
}

// Validate checks required fields and rejects unsafe/invalid arguments.
func (c Config) Validate() error {
	if strings.TrimSpace(c.NetworkName) == "" {
		return errors.New("network_name is required")
	}
	if strings.ContainsAny(c.NetworkName, "\r\n\x00") {
		return errors.New("network_name contains invalid control characters")
	}
	if strings.ContainsAny(c.NetworkSecret, "\r\n\x00") {
		return errors.New("network_secret contains invalid control characters")
	}
	if c.Socks5Port < 0 || c.Socks5Port > 65535 {
		return fmt.Errorf("socks5_port out of range: %d", c.Socks5Port)
	}
	if c.DHCP && strings.TrimSpace(c.IPv4) != "" {
		return errors.New("ipv4 and dhcp cannot both be set")
	}
	for _, p := range c.Peers {
		p = strings.TrimSpace(p)
		if p == "" {
			continue
		}
		if !strings.Contains(p, "://") {
			return fmt.Errorf("invalid peer URL %q (expected scheme://host:port)", p)
		}
	}
	for _, fwd := range c.PortForwards {
		fwd = strings.TrimSpace(fwd)
		if fwd == "" {
			continue
		}
		if !strings.HasPrefix(fwd, "tcp://") && !strings.HasPrefix(fwd, "udp://") {
			return fmt.Errorf("invalid port_forward %q (expected tcp://bind/dst or udp://bind/dst)", fwd)
		}
	}
	return nil
}

// BuildArgs constructs the CLI arguments for easytier-core.
// It always includes --no-tun so no system TUN interface is created.
func (c Config) BuildArgs() ([]string, error) {
	if err := c.Validate(); err != nil {
		return nil, err
	}
	args := []string{
		"--no-tun",
		"--network-name", strings.TrimSpace(c.NetworkName),
	}
	if secret := strings.TrimSpace(c.NetworkSecret); secret != "" {
		args = append(args, "--network-secret", secret)
	}
	if h := strings.TrimSpace(c.Hostname); h != "" {
		args = append(args, "--hostname", h)
	}
	if c.DHCP {
		args = append(args, "--dhcp")
	} else if ip := strings.TrimSpace(c.IPv4); ip != "" {
		args = append(args, "--ipv4", ip)
	}
	if proto := strings.TrimSpace(c.DefaultProtocol); proto != "" {
		args = append(args, "--default-protocol", proto)
	}

	peers := make([]string, 0, len(c.Peers))
	for _, p := range c.Peers {
		if trimmed := strings.TrimSpace(p); trimmed != "" {
			peers = append(peers, trimmed)
		}
	}
	if len(peers) == 0 {
		peers = []string{DefaultPublicPeer}
	}
	for _, p := range peers {
		args = append(args, "--peers", p)
	}

	if c.Socks5Port > 0 {
		args = append(args, "--socks5", fmt.Sprintf("%d", c.Socks5Port))
	}
	for _, fwd := range c.PortForwards {
		if trimmed := strings.TrimSpace(fwd); trimmed != "" {
			args = append(args, "--port-forward", trimmed)
		}
	}
	return args, nil
}

// FindBinary locates easytier-core using explicit config, the bundled
// easytier/ directory beside open-remote, or PATH.
func (c Config) FindBinary() (string, error) {
	if p := strings.TrimSpace(c.BinaryPath); p != "" {
		if info, err := os.Stat(p); err == nil && !info.IsDir() {
			return p, nil
		}
		return "", fmt.Errorf("configured easytier binary not found: %s", p)
	}

	exeName := "easytier-core"
	if runtime.GOOS == "windows" {
		exeName = "easytier-core.exe"
	}

	if self, err := os.Executable(); err == nil {
		dir := filepath.Dir(self)
		candidates := []string{
			filepath.Join(dir, "easytier", exeName),
			filepath.Join(dir, exeName),
		}
		for _, cand := range candidates {
			if info, err := os.Stat(cand); err == nil && !info.IsDir() {
				return cand, nil
			}
		}
	}

	if found, err := exec.LookPath(exeName); err == nil {
		return found, nil
	}
	return "", fmt.Errorf("%s not found (expected in easytier/%s beside open-remote or in PATH)", exeName, exeName)
}
