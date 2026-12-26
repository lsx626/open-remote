// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar manager (web stub).

import 'package:flutter/foundation.dart';

import 'mesh_config.dart';

class MeshManager extends ChangeNotifier {
  MeshManager._();

  static final MeshManager instance = MeshManager._();

  static bool get supported => false;

  MeshConfig get config => const MeshConfig();
  MeshStatus get status => MeshStatus.unavailable;
  String? get lastError => null;
  List<String> get logs => const [];

  Future<void> ensureLoaded() async {}
  Future<void> saveConfig(MeshConfig next, {bool? run}) async {}
  Future<void> start() async {}
  Future<void> restart() async {}
  Future<void> stop() async {}
}
