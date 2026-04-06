import 'package:flutter/material.dart';

import '../data/disaster_ready_demo.dart';
import '../models/onboarding_data.dart';

class DisasterReadyTab extends StatelessWidget {
  const DisasterReadyTab({super.key, required this.data});

  final OnboardingData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prepare as a street, not just as households.',
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Below is what a resilient locality typically plans together, followed by '
                  'example neighbours and the different resources they bring — generators, '
                  'water, comms, transport, and more.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                if (data.skills.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: scheme.primaryContainer.withValues(alpha: 0.45),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.volunteer_activism_outlined, color: scheme.primary),
                              const SizedBox(width: 10),
                              Text(
                                'You can contribute',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: data.skills
                                .map(
                                  (s) => Chip(
                                    label: Text(s),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor:
                                        scheme.surface.withValues(alpha: 0.7),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              'What the community should plan for',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final need = communityDisasterNeeds[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    elevation: 0,
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        leading: CircleAvatar(
                          backgroundColor: scheme.primary.withValues(alpha: 0.15),
                          foregroundColor: scheme.primary,
                          child: Icon(_iconForNeed(index)),
                        ),
                        title: Text(
                          need.title,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            need.summary,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ),
                        children: [
                          for (final tip in need.tips) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: textTheme.bodyMedium?.copyWith(height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: communityDisasterNeeds.length,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Who has what nearby',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Different people cover different gaps. These are illustrative profiles — '
              'your real directory would come from verified Coire members.',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final n = demoNeighbourCapabilities[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.home_work_outlined, color: scheme.primary, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  n.label,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: n.resources
                                .map(
                                  (r) => Chip(
                                    avatar: Icon(
                                      _iconForResource(r),
                                      size: 16,
                                      color: scheme.secondary,
                                    ),
                                    label: Text(r),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            n.note,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: demoNeighbourCapabilities.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  IconData _iconForNeed(int index) {
    return switch (index % 6) {
      0 => Icons.water_drop_outlined,
      1 => Icons.electrical_services_outlined,
      2 => Icons.restaurant_outlined,
      3 => Icons.podcasts_outlined,
      4 => Icons.health_and_safety_outlined,
      _ => Icons.construction_outlined,
    };
  }

  IconData _iconForResource(String r) {
    final lower = r.toLowerCase();
    if (lower.contains('water')) return Icons.water_drop_outlined;
    if (lower.contains('generator') || lower.contains('power') || lower.contains('solar')) {
      return Icons.bolt_outlined;
    }
    if (lower.contains('radio') || lower.contains('comms')) {
      return Icons.podcasts_outlined;
    }
    if (lower.contains('first aid') || lower.contains('defib') || lower.contains('medical')) {
      return Icons.medical_services_outlined;
    }
    if (lower.contains('truck') || lower.contains('bike') || lower.contains('vehicle')) {
      return Icons.local_shipping_outlined;
    }
    if (lower.contains('chainsaw') || lower.contains('tool')) {
      return Icons.hardware_outlined;
    }
    if (lower.contains('stove') || lower.contains('cook') || lower.contains('gas')) {
      return Icons.outdoor_grill_outlined;
    }
    if (lower.contains('cool')) return Icons.ac_unit_outlined;
    return Icons.inventory_2_outlined;
  }
}
