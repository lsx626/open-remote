// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar (no-TUN EasyTier integration).

//go:build !windows

package mesh

import "os/exec"

func configureCmd(_ *exec.Cmd) {}
