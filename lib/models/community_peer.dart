/// A neighbour seen over Bluetooth (Coire advertisement / scan).
class CommunityPeer {
  CommunityPeer({
    required this.deviceId,
    required this.label,
    required this.rssi,
    this.lastMessage,
    required this.lastSeen,
  });

  final String deviceId;
  final String label;
  final int rssi;
  final String? lastMessage;
  final DateTime lastSeen;
}
