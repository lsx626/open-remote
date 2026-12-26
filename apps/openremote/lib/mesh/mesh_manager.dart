// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar manager (conditional export).

export 'mesh_config.dart';
export 'mesh_manager_stub.dart'
    if (dart.library.io) 'mesh_manager_io.dart';
