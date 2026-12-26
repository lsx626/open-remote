// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote custom mesh sidecar configuration model (no-TUN EasyTier).

const String defaultEasyTierPeer = 'tcp://public.easytier.top:11010';

enum MeshStatus {
  unavailable,
  stopped,
  starting,
  running,
  error,
}

class MeshConfig {
  const MeshConfig({
    this.enabled = false,
    this.networkName = '',
    this.networkSecret = '',
    this.peer = defaultEasyTierPeer,
    this.dhcp = true,
    this.ipv4 = '',
    this.socks5Port = 10818,
    this.portForwards = const [],
  });

  final bool enabled;
  final String networkName;
  final String networkSecret;
  final String peer;
  final bool dhcp;
  final String ipv4;
  final int socks5Port;
  final List<String> portForwards;

  MeshConfig copyWith({
    bool? enabled,
    String? networkName,
    String? networkSecret,
    String? peer,
    bool? dhcp,
    String? ipv4,
    int? socks5Port,
    List<String>? portForwards,
  }) => MeshConfig(
    enabled: enabled ?? this.enabled,
    networkName: networkName ?? this.networkName,
    networkSecret: networkSecret ?? this.networkSecret,
    peer: peer ?? this.peer,
    dhcp: dhcp ?? this.dhcp,
    ipv4: ipv4 ?? this.ipv4,
    socks5Port: socks5Port ?? this.socks5Port,
    portForwards: portForwards ?? this.portForwards,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'network_name': networkName.trim(),
    'network_secret': networkSecret.trim(),
    'peers': peer.trim().isEmpty ? <String>[] : <String>[peer.trim()],
    'dhcp': dhcp,
    if (!dhcp && ipv4.trim().isNotEmpty) 'ipv4': ipv4.trim(),
    if (socks5Port > 0) 'socks5_port': socks5Port,
    if (portForwards.isNotEmpty) 'port_forwards': portForwards,
  };

  factory MeshConfig.fromJson(Map<String, Object?> json) {
    final rawPeers = json['peers'];
    var peer = defaultEasyTierPeer;
    if (rawPeers is List && rawPeers.isNotEmpty && rawPeers.first is String) {
      final first = (rawPeers.first as String).trim();
      if (first.isNotEmpty) peer = first;
    }
    final rawFwds = json['port_forwards'];
    final forwards = <String>[];
    if (rawFwds is List) {
      for (final item in rawFwds) {
        if (item is String && item.trim().isNotEmpty) {
          forwards.add(item.trim());
        }
      }
    }
    final rawPort = json['socks5_port'];
    final socks5Port = rawPort is num ? rawPort.toInt() : 0;
    return MeshConfig(
      enabled: json['enabled'] == true,
      networkName: (json['network_name'] as String? ?? '').trim(),
      networkSecret: (json['network_secret'] as String? ?? '').trim(),
      peer: peer,
      dhcp: json['dhcp'] != false,
      ipv4: (json['ipv4'] as String? ?? '').trim(),
      socks5Port: socks5Port,
      portForwards: forwards,
    );
  }
}
