// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar (no-TUN EasyTier integration).

package mesh

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/exec"
	"strings"
)

type stringSlice []string

func (s *stringSlice) String() string { return strings.Join(*s, ",") }
func (s *stringSlice) Set(v string) error {
	*s = append(*s, v)
	return nil
}

// Run executes the `open-remote mesh` CLI subcommand.
func Run(ctx context.Context, args []string, out io.Writer) error {
	flags := flag.NewFlagSet("mesh", flag.ContinueOnError)
	flags.SetOutput(os.Stderr)

	configPath := flags.String("config", "", "path to JSON mesh configuration file")
	binaryPath := flags.String("binary", "", "path to easytier-core binary (optional)")
	networkName := flags.String("network-name", "", "EasyTier network name")
	networkSecret := flags.String("network-secret", "", "EasyTier network secret")
	ipv4 := flags.String("ipv4", "", "virtual IPv4 address (e.g. 10.126.126.1/24)")
	dhcp := flags.Bool("dhcp", false, "assign virtual IPv4 via DHCP")
	socks5Port := flags.Int("socks5", 0, "local SOCKS5 proxy port for accessing the mesh (no TUN)")
	defaultProto := flags.String("default-protocol", "", "preferred transport protocol (tcp, udp, wg, ws, wss)")
	hostname := flags.String("hostname", "", "device hostname advertised in the mesh")
	printArgs := flags.Bool("print-args", false, "print resolved easytier-core arguments as JSON and exit")
	checkOnly := flags.Bool("check", false, "validate config and locate easytier-core binary, then exit")

	var peers stringSlice
	var forwards stringSlice
	flags.Var(&peers, "peer", "peer node URL (repeatable, default: "+DefaultPublicPeer+")")
	flags.Var(&forwards, "port-forward", "port forward rule tcp|udp://bind/dst (repeatable)")

	if err := flags.Parse(args); err != nil {
		return err
	}

	var cfg Config
	if *configPath != "" {
		loaded, err := LoadConfig(*configPath)
		if err != nil {
			return err
		}
		cfg = loaded
	}
	if *binaryPath != "" {
		cfg.BinaryPath = *binaryPath
	}
	if *networkName != "" {
		cfg.NetworkName = *networkName
	}
	if *networkSecret != "" {
		cfg.NetworkSecret = *networkSecret
	}
	if *ipv4 != "" {
		cfg.IPv4 = *ipv4
	}
	if *dhcp {
		cfg.DHCP = true
	}
	if *socks5Port != 0 {
		cfg.Socks5Port = *socks5Port
	}
	if *defaultProto != "" {
		cfg.DefaultProtocol = *defaultProto
	}
	if *hostname != "" {
		cfg.Hostname = *hostname
	}
	if len(peers) > 0 {
		cfg.Peers = peers
	}
	if len(forwards) > 0 {
		cfg.PortForwards = forwards
	}

	cliArgs, err := cfg.BuildArgs()
	if err != nil {
		return err
	}
	if *printArgs {
		return json.NewEncoder(out).Encode(cliArgs)
	}

	bin, err := cfg.FindBinary()
	if err != nil {
		return err
	}
	if *checkOnly {
		return json.NewEncoder(out).Encode(map[string]any{
			"ok":     true,
			"binary": bin,
			"args":   cliArgs,
			"mode":   "no-tun",
		})
	}

	cmd := exec.CommandContext(ctx, bin, cliArgs...)
	cmd.Stdout = out
	cmd.Stderr = os.Stderr
	configureCmd(cmd)

	fmt.Fprintf(os.Stderr, "[mesh] starting %s (no-tun mode, network=%s)\n", bin, cfg.NetworkName)
	err = cmd.Run()
	if err != nil && errors.Is(ctx.Err(), context.Canceled) {
		return context.Canceled
	}
	return err
}
