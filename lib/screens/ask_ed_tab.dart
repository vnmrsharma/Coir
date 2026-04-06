import 'dart:math';

import 'package:flutter/material.dart';

import '../data/disaster_ready_demo.dart';
import '../models/onboarding_data.dart';

class AskEdTab extends StatefulWidget {
  const AskEdTab({super.key, required this.data});

  final OnboardingData data;

  @override
  State<AskEdTab> createState() => _AskEdTabState();
}

class _AskEdTabState extends State<AskEdTab> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_AskEdMessage> _messages = [];
  bool _isThinking = false;

  static const _quickPrompts = <String>[
    'What should our community prepare first?',
    'Who nearby has power or water resources?',
    'Make a 24-hour outage plan for my postcode',
    'How do we coordinate vulnerable neighbours?',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      _AskEdMessage(
        fromUser: false,
        text:
            'Hi, I am AskEd. I run locally on your device and can help with disaster readiness using your Coire community resource data.',
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isThinking) return;
    _controller.clear();

    setState(() {
      _messages.add(_AskEdMessage(fromUser: true, text: text));
      _isThinking = true;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 700));
    final response = _buildResponse(text);

    if (!mounted) return;
    setState(() {
      _messages.add(_AskEdMessage(fromUser: false, text: response));
      _isThinking = false;
    });
    _scrollToBottom();
  }

  String _buildResponse(String prompt) {
    final q = prompt.toLowerCase();
    final rng = Random(prompt.hashCode ^ 0xC01AE);

    final communityAreas = communityDisasterNeeds
        .take(3)
        .map((n) => '- ${n.title}: ${n.tips.first}')
        .join('\n');

    final resourceSnapshot = demoNeighbourCapabilities
        .take(3)
        .map((n) => '- ${n.label}: ${n.resources.take(2).join(', ')}')
        .join('\n');

    if (q.contains('power') || q.contains('generator')) {
      return 'Priority for power resilience in ${widget.data.postcode}:\n'
          '1) Register households needing powered medical support.\n'
          '2) Pool safe generator points and extension coverage.\n'
          '3) Set timed charging windows for phones/radios.\n\n'
          'Current community signals:\n$resourceSnapshot';
    }

    if (q.contains('water') || q.contains('food') || q.contains('prepare')) {
      return 'For first 24-48 hours, focus on water, food, and coordination:\n'
          '$communityAreas\n\n'
          'Suggested immediate action: create one street-level inventory form '
          'and assign two volunteers to maintain it twice daily.';
    }

    if (q.contains('vulnerable') || q.contains('elder') || q.contains('medical')) {
      return 'Protection plan for vulnerable neighbours:\n'
          '- Maintain an opt-in list with flat number, contact, and medical dependencies.\n'
          '- Pair each vulnerable home with two check-in households.\n'
          '- Schedule welfare checks morning/evening during outages.\n'
          '- Keep priority route open for ambulance access.\n\n'
          'I can also draft a check-in rota if you want.';
    }

    if (q.contains('who') || q.contains('nearby') || q.contains('resource')) {
      return 'Here are examples of nearby resource holders from your current '
          'community dataset:\n$resourceSnapshot\n\n'
          'Tip: classify these into Power, Water, Mobility, Medical, and Comms '
          'for faster dispatch in emergencies.';
    }

    final randomNeed = communityDisasterNeeds[rng.nextInt(communityDisasterNeeds.length)];
    final randomNeighbour =
        demoNeighbourCapabilities[rng.nextInt(demoNeighbourCapabilities.length)];

    return 'Based on your locality (${widget.data.postcode}, ${widget.data.country}), '
        'start with ${randomNeed.title.toLowerCase()}.\n'
        'First step: ${randomNeed.tips.first}\n\n'
        'Community leverage: ${randomNeighbour.label} can support with '
        '${randomNeighbour.resources.take(2).join(' and ')}.\n\n'
        'If you want, ask me for a timeline (2-hour, 24-hour, or 7-day).';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: scheme.primary.withValues(alpha: 0.12),
                foregroundColor: scheme.primary,
                child: const Icon(Icons.memory_outlined, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AskEd (Local Assistant)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Runs locally. Uses Disaster Ready + community resources context.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, i) {
              final prompt = _quickPrompts[i];
              return ActionChip(
                avatar: const Icon(Icons.bolt, size: 16),
                label: Text(prompt),
                onPressed: () => _sendPrompt(prompt),
              );
            },
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemCount: _quickPrompts.length,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            itemCount: _messages.length + (_isThinking ? 1 : 0),
            itemBuilder: (context, index) {
              if (_isThinking && index == _messages.length) {
                return _ThinkingBubble(colorScheme: scheme);
              }
              final message = _messages[index];
              final isUser = message.fromUser;
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.84,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? scheme.primary : scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(isUser ? 14 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 14),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isUser ? scheme.onPrimary : scheme.onSurface,
                      height: 1.35,
                    ),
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
                      hintText: 'Ask about resources, preparedness, or coordination...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _sendPrompt,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _isThinking ? null : () => _sendPrompt(_controller.text),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Ask'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AskEdMessage {
  const _AskEdMessage({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(14),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(14),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text('AskEd is thinking...'),
          ],
        ),
      ),
    );
  }
}
