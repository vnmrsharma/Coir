import 'package:flutter/material.dart';

import '../models/onboarding_data.dart';
import 'dashboard_screen.dart';

const _suggestedSkills = <String>[
  'First aid / CPR',
  'Basic electrician',
  'Plumbing',
  'Carpentry / DIY',
  'Cooking / food prep',
  'Childcare',
  'Elder care',
  'Generator / backup power',
  'Water safety',
  'Radio / comms',
  'Mental health first aid',
  'Multilingual',
];

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.data});

  final OnboardingData data;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _customSkillController;

  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.data.name);
    _emailController = TextEditingController(text: widget.data.email);
    _phoneController = TextEditingController(text: widget.data.phone);
    _customSkillController = TextEditingController();
    _selected.addAll(widget.data.skills);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _customSkillController.dispose();
    super.dispose();
  }

  bool _looksLikeEmail(String s) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
  }

  void _toggleSkill(String s) {
    setState(() {
      if (_selected.contains(s)) {
        _selected.remove(s);
      } else {
        _selected.add(s);
      }
    });
  }

  void _addCustomSkill() {
    final raw = _customSkillController.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      _selected.add(raw);
      _customSkillController.clear();
    });
  }

  void _finish() {
    if (!_formKey.currentState!.validate()) return;
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one skill or resource you can offer.'),
        ),
      );
      return;
    }

    widget.data.name = _nameController.text.trim();
    widget.data.email = _emailController.text.trim();
    widget.data.phone = _phoneController.text.trim();
    widget.data.skills
      ..clear()
      ..addAll(_selected);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => DashboardScreen(data: widget.data)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your profile'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Text(
                'Tell neighbours who you are and what you can contribute when '
                'someone needs help.',
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if ((v?.trim().length ?? 0) < 2) {
                    return 'Enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (!_looksLikeEmail(s)) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: 'Include country code if you can',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final digits = RegExp(r'\d').allMatches(v ?? '').length;
                  if (digits < 8) {
                    return 'Enter a phone number we can reach you on';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              Text(
                'First responder skills & resources',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap anything that applies. You can add your own below.',
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _suggestedSkills.map((s) {
                  final on = _selected.contains(s);
                  return FilterChip(
                    label: Text(s),
                    selected: on,
                    onSelected: (_) => _toggleSkill(s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customSkillController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Add another skill',
                        hintText: 'e.g. chainsaw, 4×4 with winch',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addCustomSkill(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: IconButton.filled(
                      onPressed: _addCustomSkill,
                      icon: const Icon(Icons.add),
                      tooltip: 'Add skill',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _finish,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Join Coire'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
