import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/community_peer.dart';

/// Custom Coire service so only this app’s advertisements match the scan filter.
final Guid coireServiceGuid = Guid('a1b2c3d4-5e6f-7890-abcd-ef1234567890');

/// Test manufacturer ID (Bluetooth SIG test range). Payload is app-defined.
const int coireManufacturerId = 0xFFFF;

/// Coordinates BLE visibility + scanning + tiny broadcast payloads (no internet).
///
/// On **Android**, name + message are packed into manufacturer data so neighbours
/// can read updates while scanning. **iOS** advertising is stricter; neighbours
/// still appear when they broadcast the Coire service, but long text is best effort.
class CommunityBleCoordinator {
  CommunityBleCoordinator({required this.displayFirstName});

  final String displayFirstName;

  bool _initialized = false;
  bool _visible = false;
  bool _scanning = false;
  String _outboundMessage = '';

  StreamSubscription<List<ScanResult>>? _scanSub;
  final Map<String, CommunityPeer> _peers = {};

  bool get isVisible => _visible;

  String get outboundMessage => _outboundMessage;

  static bool get supportedMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> ensureReady() async {
    if (!supportedMobile) return false;
    if (!await FlutterBluePlus.isSupported) return false;

    if (defaultTargetPlatform == TargetPlatform.android) {
      await Permission.bluetoothScan.request();
      await Permission.bluetoothConnect.request();
      await Permission.bluetoothAdvertise.request();
    } else {
      await Permission.bluetooth.request();
    }

    _initialized = true;
    return true;
  }

  /// Updates the text neighbours may read from your advertisements (Android) / name (iOS).
  Future<void> setOutboundMessage(String text) async {
    _outboundMessage = text;
    if (_visible) await _restartAdvertising();
  }

  Future<void> setVisible(bool on) async {
    _visible = on;
    if (!_initialized) return;
    if (on) {
      await _restartAdvertising();
    } else {
      await FlutterBlePeripheral().stop();
    }
  }

  Future<void> _restartAdvertising() async {
    if (!_visible || !_initialized) return;

    await FlutterBlePeripheral().stop();
    await Future<void>.delayed(const Duration(milliseconds: 120));

    if (defaultTargetPlatform == TargetPlatform.android) {
      final payload = _buildMfgPayload(displayFirstName, _outboundMessage);
      await FlutterBlePeripheral().start(
        advertiseData: AdvertiseData(
          serviceUuid: coireServiceGuid.toString(),
          includeDeviceName: false,
          manufacturerId: coireManufacturerId,
          manufacturerData: payload,
        ),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await FlutterBlePeripheral().start(
        advertiseData: AdvertiseData(
          serviceUuids: [coireServiceGuid.toString()],
          includeDeviceName: false,
          localName: _iosLocalName(displayFirstName, _outboundMessage),
        ),
      );
    }
  }

  /// Short BLE name on iOS (tight character budget in the advertisement).
  static String _iosLocalName(String name, String msg) {
    final short = name.length > 4 ? name.substring(0, 4) : name;
    if (msg.trim().isEmpty) return 'C·$short';
    final ping = msg.replaceAll(RegExp(r'\s+'), ' ').trim();
    final clip = ping.length > 5 ? ping.substring(0, 5) : ping;
    return 'C·$clip';
  }

  static Uint8List _buildMfgPayload(String displayName, String message) {
    final nameBytes = utf8.encode(
      displayName.length > 8 ? displayName.substring(0, 8) : displayName,
    );
    final msgBytes = utf8.encode(
      message.length > 18 ? message.substring(0, 18) : message,
    );
    return Uint8List.fromList([
      0xC0,
      0x43,
      nameBytes.length,
      ...nameBytes,
      msgBytes.length,
      ...msgBytes,
    ]);
  }

  static ({String name, String message})? parseManufacturer(Map<int, List<int>> data) {
    final raw = data[coireManufacturerId];
    if (raw == null || raw.length < 4) return null;
    if (raw[0] != 0xC0 || raw[1] != 0x43) return null;
    final nl = raw[2];
    if (raw.length < 3 + nl + 1) return null;
    final name = utf8.decode(raw.sublist(3, 3 + nl), allowMalformed: true);
    final ml = raw[3 + nl];
    final start = 4 + nl;
    if (raw.length < start + ml) return null;
    final msg = utf8.decode(raw.sublist(start, start + ml), allowMalformed: true);
    return (name: name, message: msg);
  }

  void startPeerScan(void Function(Map<String, CommunityPeer>) onPeers) {
    if (!_initialized || _scanning) return;
    _scanning = true;
    _scanSub?.cancel();

    FlutterBluePlus.startScan(
      withServices: [coireServiceGuid],
      continuousUpdates: true,
      removeIfGone: const Duration(seconds: 14),
      androidScanMode: AndroidScanMode.lowLatency,
    );

    _scanSub = FlutterBluePlus.onScanResults.listen((results) {
      final now = DateTime.now();
      for (final r in results) {
        final id = r.device.remoteId.str;
        final parsed = parseManufacturer(r.advertisementData.manufacturerData);
        final label = parsed != null
            ? parsed.name
            : (r.advertisementData.advName.isNotEmpty
                ? r.advertisementData.advName
                : r.device.platformName);
        final msg = parsed?.message;
        _peers[id] = CommunityPeer(
          deviceId: id,
          label: label.isEmpty ? 'Neighbour' : label,
          rssi: r.rssi,
          lastMessage: msg != null && msg.isNotEmpty ? msg : null,
          lastSeen: now,
        );
      }
      onPeers(Map<String, CommunityPeer>.from(_peers));
    });
  }

  void stopPeerScan() {
    _scanSub?.cancel();
    _scanSub = null;
    _scanning = false;
    unawaited(FlutterBluePlus.stopScan());
  }

  Future<void> dispose() async {
    stopPeerScan();
    await FlutterBlePeripheral().stop();
  }
}
