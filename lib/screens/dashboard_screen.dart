import 'package:flutter/material.dart';

import '../models/onboarding_data.dart';
import 'ask_ed_tab.dart';
import 'community_message_tab.dart';
import 'disaster_ready_tab.dart';
import 'home_screen.dart';
import 'my_locality_tab.dart';

/// Main shell after onboarding.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.data});

  final OnboardingData data;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titles = [
      'My Locality',
      'Disaster Ready',
      'Community messages',
      'AskEd',
      'You',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          MyLocalityTab(data: widget.data),
          DisasterReadyTab(data: widget.data),
          CommunityMessageTab(data: widget.data, active: _tabIndex == 2),
          AskEdTab(data: widget.data),
          ProfileOverviewBody(data: widget.data),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(
            top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              height: 76,
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontSize: 10.5,
                  height: 1.05,
                  letterSpacing: -0.1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  size: 24,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                );
              }),
              indicatorColor: scheme.primaryContainer.withValues(alpha: 0.8),
            ),
            child: NavigationBar(
              selectedIndex: _tabIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.location_on_outlined),
                  selectedIcon: Icon(Icons.location_on),
                  label: 'My Locality',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shield_outlined),
                  selectedIcon: Icon(Icons.shield),
                  label: 'Disaster Ready',
                ),
                NavigationDestination(
                  icon: Icon(Icons.forum_outlined),
                  selectedIcon: Icon(Icons.forum),
                  label: 'Community',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome),
                  label: 'AskEd',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'You',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
