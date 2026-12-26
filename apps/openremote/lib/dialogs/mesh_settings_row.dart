// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom Settings row for built-in EasyTier no-TUN mesh.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:openremote_ui/openremote_ui.dart';

import '../mesh/mesh_manager.dart';

class EasyTierMeshRow extends StatefulWidget {
  const EasyTierMeshRow({super.key});

  @override
  State<EasyTierMeshRow> createState() => _EasyTierMeshRowState();
}

class _EasyTierMeshRowState extends State<EasyTierMeshRow> {
  final _manager = MeshManager.instance;

  @override
  void initState() {
    super.initState();
    _manager.addListener(_onChanged);
    unawaited(_manager.ensureLoaded());
  }

  @override
  void dispose() {
    _manager.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  bool get _zh => Localizations.localeOf(context).languageCode == 'zh';
  String _t(String zh, String en) => _zh ? zh : en;

  String _statusSubtitle() => switch (_manager.status) {
    MeshStatus.unavailable => _t(
      '未检测到内置内核（easytier-core）',
      'Bundled core not found (easytier-core)',
    ),
    MeshStatus.starting => _t('正在启动（无 TUN）...', 'Starting (no-TUN)...'),
    MeshStatus.running => _t(
      '运行中（无 TUN）· ${_manager.config.networkName}',
      'Running (no-TUN) · ${_manager.config.networkName}',
    ),
    MeshStatus.error =>
      _manager.lastError ?? _t('启动失败', 'Failed to start'),
    MeshStatus.stopped =>
      _manager.config.networkName.isEmpty
          ? _t('点击配置网络名与密钥（不影响 v2rayN）', 'Configure network name and secret (no TUN)')
          : _t('已停止 · ${_manager.config.networkName}', 'Stopped · ${_manager.config.networkName}'),
  };

  Future<void> _openDialog() async {
    final current = _manager.config;
    final nameCtrl = TextEditingController(text: current.networkName);
    final secretCtrl = TextEditingController(text: current.networkSecret);
    final peerCtrl = TextEditingController(text: current.peer);
    final ipv4Ctrl = TextEditingController(text: current.ipv4);
    final socksCtrl = TextEditingController(
      text: current.socks5Port > 0 ? '${current.socks5Port}' : '',
    );
    final fwdCtrl = TextEditingController(
      text: current.portForwards.join('\n'),
    );
    var dhcp = current.dhcp;
    var enabled = current.enabled;
    String? error;

    await showOUDialog<void>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          Future<void> save() async {
            final name = nameCtrl.text.trim();
            final socksText = socksCtrl.text.trim();
            final socksPort = socksText.isEmpty ? 0 : int.tryParse(socksText);
            if (enabled && name.isEmpty) {
              setModal(() => error = _t('请输入网络名称', 'Network name is required'));
              return;
            }
            if (socksText.isNotEmpty &&
                (socksPort == null || socksPort < 0 || socksPort > 65535)) {
              setModal(() => error = _t('SOCKS5 端口无效', 'Invalid SOCKS5 port'));
              return;
            }
            final forwards = fwdCtrl.text
                .split('\n')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            final next = MeshConfig(
              enabled: enabled,
              networkName: name,
              networkSecret: secretCtrl.text.trim(),
              peer: peerCtrl.text.trim().isEmpty
                  ? defaultEasyTierPeer
                  : peerCtrl.text.trim(),
              dhcp: dhcp,
              ipv4: ipv4Ctrl.text.trim(),
              socks5Port: socksPort ?? 0,
              portForwards: forwards,
            );
            await _manager.saveConfig(next, run: enabled);
            if (ctx.mounted) Navigator.pop(ctx);
          }

          return ORDialog(
            width: 480,
            title: _t('内置组网（EasyTier 无 TUN）', 'Built-in Mesh (EasyTier no-TUN)'),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ORListGroup(
                    children: [
                      ORListRow(
                        title: _t('启用无 TUN 组网', 'Enable no-TUN mesh'),
                        subtitle: _t(
                          '不创建虚拟网卡，不与 v2rayN 抢路由',
                          'No virtual adapter; coexists with proxies',
                        ),
                        trailing: ORSwitch(
                          value: enabled,
                          onChanged: (v) => setModal(() {
                            enabled = v;
                            error = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ORSpace.md),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: _t('网络名称', 'Network name'),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: ORSpace.sm),
                  TextField(
                    controller: secretCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: _t('网络密钥（可选）', 'Network secret (optional)'),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: ORSpace.sm),
                  TextField(
                    controller: peerCtrl,
                    decoration: InputDecoration(
                      labelText: _t('公共/自建节点', 'Peer node URL'),
                      hintText: defaultEasyTierPeer,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: ORSpace.sm),
                  ORListGroup(
                    children: [
                      ORListRow(
                        title: _t('DHCP 自动分配虚拟 IP', 'Assign IPv4 via DHCP'),
                        trailing: ORSwitch(
                          value: dhcp,
                          onChanged: (v) => setModal(() => dhcp = v),
                        ),
                      ),
                    ],
                  ),
                  if (!dhcp) ...[
                    const SizedBox(height: ORSpace.sm),
                    TextField(
                      controller: ipv4Ctrl,
                      decoration: InputDecoration(
                        labelText: _t('手动虚拟 IPv4', 'Manual IPv4'),
                        hintText: '10.126.126.1/24',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                  const SizedBox(height: ORSpace.sm),
                  TextField(
                    controller: socksCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _t('本地 SOCKS5 端口（可选）', 'Local SOCKS5 port (optional)'),
                      hintText: '10808',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: ORSpace.sm),
                  TextField(
                    controller: fwdCtrl,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: _t('端口转发规则（每行一条）', 'Port forwards (one per line)'),
                      hintText: 'tcp://127.0.0.1:42999/10.126.126.2:42999',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: ORSpace.sm),
                    Text(
                      error!,
                      style: TextStyle(color: ctx.or.colors.danger, fontSize: 12),
                    ),
                  ],
                  if (_manager.logs.isNotEmpty) ...[
                    const SizedBox(height: ORSpace.md),
                    Container(
                      height: 110,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ctx.or.colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SingleChildScrollView(
                        reverse: true,
                        child: SelectableText(
                          _manager.logs.join('\n'),
                          style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: ORSpace.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ORButton(
                        label: _t('取消', 'Cancel'),
                        variant: ORButtonVariant.secondary,
                        onPressed: () => Navigator.pop(ctx),
                      ),
                      const SizedBox(width: ORSpace.sm),
                      ORButton(
                        label: _t('保存并应用', 'Save & Apply'),
                        onPressed: () => unawaited(save()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    nameCtrl.dispose();
    secretCtrl.dispose();
    peerCtrl.dispose();
    ipv4Ctrl.dispose();
    socksCtrl.dispose();
    fwdCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!MeshManager.supported) return const SizedBox.shrink();
    final running = _manager.status == MeshStatus.running ||
        _manager.status == MeshStatus.starting;
    return ORListRow(
      title: _t('内置组网（EasyTier 无 TUN）', 'Built-in Mesh (EasyTier no-TUN)'),
      subtitle: _statusSubtitle(),
      onTap: _openDialog,
      trailing: ORSwitch(
        value: running,
        onChanged: _manager.status == MeshStatus.unavailable
            ? null
            : (v) {
                if (v) {
                  if (_manager.config.networkName.trim().isEmpty) {
                    unawaited(_openDialog());
                  } else {
                    unawaited(
                      _manager.saveConfig(
                        _manager.config.copyWith(enabled: true),
                        run: true,
                      ),
                    );
                  }
                } else {
                  unawaited(
                    _manager.saveConfig(
                      _manager.config.copyWith(enabled: false),
                      run: false,
                    ),
                  );
                }
              },
      ),
    );
  }
}
