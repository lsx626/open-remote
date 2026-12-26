// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar manager (desktop dart:io implementation).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../ctl/cli_installer.dart';
import 'mesh_config.dart';

class MeshManager extends ChangeNotifier {
  MeshManager._();

  static final MeshManager instance = MeshManager._();

  static bool get supported =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  MeshConfig _config = const MeshConfig();
  MeshStatus _status = MeshStatus.stopped;
  String? _lastError;
  final List<String> _logs = <String>[];
  Process? _process;
  bool _loaded = false;
  int _generation = 0;

  MeshConfig get config => _config;
  MeshStatus get status => _status;
  String? get lastError => _lastError;
  List<String> get logs => List.unmodifiable(_logs);

  File _configFile() {
    final env = Platform.environment;
    final base = Platform.isWindows
        ? (env['APPDATA'] ?? Directory.current.path)
        : Platform.isMacOS
            ? '${env['HOME'] ?? '.'}/Library/Application Support'
            : (env['XDG_CONFIG_HOME'] ?? '${env['HOME'] ?? '.'}/.config');
    return File('$base${Platform.pathSeparator}OpenRemote${Platform.pathSeparator}mesh.json');
  }

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    if (!supported) {
      _status = MeshStatus.unavailable;
      notifyListeners();
      return;
    }
    try {
      final file = _configFile();
      if (file.existsSync()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, Object?>) {
          _config = MeshConfig.fromJson(decoded);
        } else if (decoded is Map) {
          _config = MeshConfig.fromJson(
            decoded.map((k, v) => MapEntry(k.toString(), v)),
          );
        }
      }
    } catch (e) {
      _lastError = e.toString();
    }
    if (openRemoteCliPath() == null) {
      _status = MeshStatus.unavailable;
    } else if (_config.enabled && _config.networkName.isNotEmpty) {
      unawaited(start());
      return;
    }
    notifyListeners();
  }

  Future<void> saveConfig(MeshConfig next, {bool? run}) async {
    _config = next;
    final file = _configFile();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(_config.toJson()),
    );
    notifyListeners();
    final shouldRun = run ?? _config.enabled;
    if (shouldRun && _config.networkName.isNotEmpty) {
      await restart();
    } else {
      await stop();
    }
  }

  Future<void> start() async {
    if (!supported) {
      _status = MeshStatus.unavailable;
      notifyListeners();
      return;
    }
    final cli = openRemoteCliPath();
    if (cli == null) {
      _status = MeshStatus.unavailable;
      _lastError = 'open-remote executable not found';
      notifyListeners();
      return;
    }
    if (_config.networkName.trim().isEmpty) {
      _status = MeshStatus.error;
      _lastError = 'Network name is required';
      notifyListeners();
      return;
    }
    await stop();
    final gen = ++_generation;
    _status = MeshStatus.starting;
    _lastError = null;
    _logs.clear();
    notifyListeners();

    try {
      final file = _configFile();
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(_config.toJson()),
      );
      final proc = await Process.start(
        cli,
        ['mesh', '-config', file.path],
        runInShell: false,
      );
      if (gen != _generation) {
        proc.kill();
        return;
      }
      _process = proc;
      _status = MeshStatus.running;
      notifyListeners();

      void appendLines(Stream<List<int>> stream) {
        stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen((line) {
          if (gen != _generation) return;
          if (_logs.length >= 60) _logs.removeAt(0);
          _logs.add(line);
          notifyListeners();
        });
      }

      appendLines(proc.stdout);
      appendLines(proc.stderr);

      unawaited(proc.exitCode.then((code) {
        if (gen != _generation) return;
        _process = null;
        if (code == 0) {
          _status = MeshStatus.stopped;
        } else {
          _status = MeshStatus.error;
          _lastError = _logs.isNotEmpty
              ? _logs.last
              : 'easytier-core exited with code $code';
        }
        notifyListeners();
      }));
    } catch (e) {
      if (gen != _generation) return;
      _process = null;
      _status = MeshStatus.error;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  Future<void> restart() async {
    await stop();
    await start();
  }

  Future<void> stop() async {
    _generation++;
    final proc = _process;
    _process = null;
    if (proc != null) {
      if (Platform.isWindows) {
        try {
          await Process.run(
            'taskkill',
            ['/PID', '${proc.pid}', '/T', '/F'],
            runInShell: false,
          );
        } catch (_) {}
      }
      proc.kill();
      try {
        await proc.exitCode.timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
    if (_status != MeshStatus.unavailable) {
      _status = MeshStatus.stopped;
      _lastError = null;
    }
    notifyListeners();
  }
}
