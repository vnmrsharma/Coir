import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/community_peer.dart';
import '../services/community_ble_coordinator.dart';

class _ChatLine {
  _ChatLine({required this.fromSelf, required this.text, required this.at});

  final bool fromSelf;
  final String text;
  final DateTime at;
}

class CommunityChatScreen extends StatefulWidget {
  const CommunityChatScreen({
    super.key,
    required this.coordinator,
    required this.peer,
    required this.selfLabel,
  });

  final CommunityBleCoordinator coordinator;
  final CommunityPeer peer;
  final String selfLabel;

  @override
  State<CommunityChatScreen> createState() => _CommunityChatScreenState();
}

class _CommunityChatScreenState extends State<CommunityChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _lines = <_ChatLine>[];
  StreamSubscription<List<ScanResult>>? _sub;
  String _lastInbound = '';

  @override
  void initState() {
    super.initState();
    if (widget.peer.lastMessage != null && widget.peer.lastMessage!.isNotEmpty) {
      _lines.add(
        _ChatLine(
          fromSelf: false,
          text: widget.peer.lastMessage!,
          at: DateTime.now(),
        ),
      );
      _lastInbound = widget.peer.lastMessage!;
    }

    _sub = FlutterBluePlus.onScanResults.listen((results) {
      for (final r in results) {
        if (r.device.remoteId.str != widget.peer.deviceId) continue;
        final parsed = CommunityBleCoordinator.parseManufacturer(r.advertisementData.manufacturerData);
        final text = parsed?.message ?? '';
        if (text.isEmpty || text == _lastInbound) continue;
        _lastInbound = text;
        if (!mounted) return;
        setState(() {
          _lines.add(_ChatLine(fromSelf: false, text: text, at: DateTime.now()));
        });
        _scrollToEnd();
      }
    });
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() {
      _lines.add(_ChatLine(fromSelf: true, text: text, at: DateTime.now()));
    });
    _scrollToEnd();
    await widget.coordinator.setOutboundMessage(text);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.peer.label),
      ),
      body: Column(
        children: [
          Material(
            color: scheme.primaryContainer.withValues(alpha: 0.35),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bluetooth, size: 20, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Thread is over Bluetooth only — no internet. '
                      'They must keep Coire open with visibility on. '
                      'Android carries longer text in the broadcast packet; iOS is more limited.',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _lines.length,
              itemBuilder: (context, i) {
                final line = _lines[i];
                final bubble =
                    line.fromSelf ? scheme.primary : scheme.surfaceContainerHigh;
                final fg = line.fromSelf ? scheme.onPrimary : scheme.onSurface;
                return Align(
                  alignment: line.fromSelf ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
                    decoration: BoxDecoration(
                      color: bubble,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(line.fromSelf ? 16 : 4),
                        bottomRight: Radius.circular(line.fromSelf ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.fromSelf ? '${widget.selfLabel} (you)' : widget.peer.label,
                          style: textTheme.labelSmall?.copyWith(
                            color: fg.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(line.text, style: textTheme.bodyMedium?.copyWith(color: fg, height: 1.35)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Short status or need…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _send,
                    child: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
