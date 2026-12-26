// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar (no-TUN EasyTier integration).

//go:build windows

package mesh

import (
	"os/exec"
	"syscall"
)

func configureCmd(cmd *exec.Cmd) {
	cmd.SysProcAttr = &syscall.SysProcAttr{
		HideWindow:    true,
		CreationFlags: 0x08000000, // CREATE_NO_WINDOW
	}
}
