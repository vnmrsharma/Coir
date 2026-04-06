import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/community_peer.dart';
import '../models/onboarding_data.dart';
import '../services/community_ble_coordinator.dart';
import 'community_chat_screen.dart';

class CommunityMessageTab extends StatefulWidget {
  const CommunityMessageTab({
    super.key,
    required this.data,
    required this.active,
  });

  final OnboardingData data;

  /// True when this tab is selected (avoids Bluetooth permission prompts on other tabs).
  final bool active;

  @override
  State<CommunityMessageTab> createState() => _CommunityMessageTabState();
}

class _CommunityMessageTabState extends State<CommunityMessageTab> {
  late final CommunityBleCoordinator _ble;
  bool _ready = false;
  bool _checking = false;
  bool _bootOnce = false;
  bool _visibleToNeighbours = false;
  bool _scanningEnabled = true;
  final Map<String, CommunityPeer> _livePeers = {};
  CommunityPeer? _demoVinPeer;
  Timer? _demoTimer;
  List<CommunityPeer> _peers = [];
  static const String _demoVinPeerId = 'demo-vin-paramedic';

  static String _firstName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    return parts.isEmpty ? 'Neighbour' : parts.first;
  }

  @override
  void initState() {
    super.initState();
    _ble = CommunityBleCoordinator(displayFirstName: _firstName(widget.data.name));
    if (widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onTabBecameVisible());
    }
  }

  @override
  void didUpdateWidget(covariant CommunityMessageTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _onTabBecameVisible();
    }
    if (!widget.active && oldWidget.active) {
      _ble.stopPeerScan();
    }
  }

  Future<void> _onTabBecameVisible() async {
    if (_bootOnce) {
      if (_ready && _scanningEnabled) {
        _ble.startPeerScan(_onPeersUpdate);
      }
      return;
    }
    _bootOnce = true;
    setState(() => _checking = true);
    if (!CommunityBleCoordinator.supportedMobile) {
      setState(() {
        _checking = false;
        _ready = false;
      });
      return;
    }
    final ok = await _ble.ensureReady();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _ready = ok;
    });
    if (ok && _scanningEnabled) {
      _ble.startPeerScan(_onPeersUpdate);
    }
  }

  void _onPeersUpdate(Map<String, CommunityPeer> map) {
    if (!mounted) return;
    _livePeers
      ..clear()
      ..addAll(map);
    _rebuildPeerList();
  }

  Future<void> _onVisibleChanged(bool v) async {
    setState(() => _visibleToNeighbours = v);
    if (v) {
      _scheduleDemoVinProfile();
    } else {
      _demoTimer?.cancel();
      _demoVinPeer = null;
      _rebuildPeerList();
    }
    await _ble.setVisible(v);
  }

  Future<void> _onScanningChanged(bool v) async {
    setState(() => _scanningEnabled = v);
    if (v) {
      if (_ready) _ble.startPeerScan(_onPeersUpdate);
    } else {
      _ble.stopPeerScan();
      _livePeers.clear();
      _rebuildPeerList();
    }
  }

  void _scheduleDemoVinProfile() {
    _demoTimer?.cancel();
    _demoTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted || !_visibleToNeighbours) return;
      _demoVinPeer = CommunityPeer(
        deviceId: _demoVinPeerId,
        label: 'Vin',
        rssi: -46,
        lastMessage: 'Paramedic abilities · Advanced trauma care · First aid lead',
        lastSeen: DateTime.now(),
      );
      _rebuildPeerList();
    });
  }

  void _rebuildPeerList() {
    final merged = <String, CommunityPeer>{..._livePeers};
    if (_demoVinPeer != null) {
      merged[_demoVinPeer!.deviceId] = _demoVinPeer!;
    }
    final list = merged.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));
    if (!mounted) return;
    setState(() => _peers = list);
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    _ble.dispose();
    super.dispose();
  }

  void _openChat(CommunityPeer peer) {
    final first = _CommunityMessageTabState._firstName(widget.data.name);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CommunityChatScreen(
          coordinator: _ble,
          peer: peer,
          selfLabel: first,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (kIsWeb || !CommunityBleCoordinator.supportedMobile) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            'Community messaging uses Bluetooth on your phone. Open Coire on an Android or iOS device.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
          ),
        ),
      );
    }

    if (!widget.active && !_bootOnce) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Text(
            'Community messages',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap Community in the bottom bar to turn on Bluetooth neighbour chat. '
            'We only request Bluetooth permission when you open this section.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      );
    }

    if (_checking) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_ready) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            'Bluetooth is not available or permission was denied. Enable Bluetooth and allow Coire access in Settings.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'No mobile network needed',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Coire uses Bluetooth Low Energy so nearby neighbours running Coire can see each other '
          'and exchange short status messages when towers and Wi‑Fi are down. '
          'Range is roughly tens of metres — move closer in dense buildings.',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          child: SwitchListTile(
            title: const Text('Visible to neighbours'),
            subtitle: const Text(
              'Broadcasts that you are available (Coire Bluetooth signal). Turn off to go quiet.',
            ),
            value: _visibleToNeighbours,
            onChanged: _ready ? _onVisibleChanged : null,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          child: SwitchListTile(
            title: const Text('Scan for neighbours'),
            subtitle: const Text(
              'Listen for other Coire devices nearby. Uses more battery while on.',
            ),
            value: _scanningEnabled,
            onChanged: _ready ? _onScanningChanged : null,
          ),
        ),
        const SizedBox(height: 20),
        if (_visibleToNeighbours)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt, size: 18, color: scheme.tertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _demoVinPeer == null
                        ? 'Demo mode: searching for nearby volunteers...'
                        : 'Demo mode: Vin (Paramedic) is now in range.',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.bluetooth_searching, color: scheme.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              'People in range',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${_peers.length} seen',
              style: textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_peers.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              _scanningEnabled
                  ? 'No Coire neighbours detected yet. Ask others to open this tab and enable visibility.'
                  : 'Turn on scanning to discover neighbours.',
              style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          )
        else
          ..._peers.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _openChat(p),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: (p.deviceId == _demoVinPeerId
                                  ? Colors.red
                                  : scheme.primary)
                              .withValues(alpha: 0.15),
                          foregroundColor:
                              p.deviceId == _demoVinPeerId ? Colors.red : scheme.primary,
                          child: Icon(
                            p.deviceId == _demoVinPeerId
                                ? Icons.medical_services_outlined
                                : Icons.person_outline,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.label,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.lastMessage != null && p.lastMessage!.isNotEmpty
                                    ? p.lastMessage!
                                    : 'Tap to open a Bluetooth thread',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(Icons.chat_bubble_outline, color: scheme.outline, size: 20),
                            const SizedBox(height: 4),
                            Text('${p.rssi} dBm', style: textTheme.labelSmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
