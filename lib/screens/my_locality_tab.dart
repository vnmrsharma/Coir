import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/demo_map_pois.dart';
import '../models/map_poi.dart';
import '../models/onboarding_data.dart';

/// Map + local services for the “My Locality” destination.
class MyLocalityTab extends StatefulWidget {
  const MyLocalityTab({super.key, required this.data});

  final OnboardingData data;

  @override
  State<MyLocalityTab> createState() => _MyLocalityTabState();
}

class _MyLocalityTabState extends State<MyLocalityTab> {
  final MapController _mapController = MapController();
  late String _selectedId;
  static const double _selectZoom = 15.2;

  @override
  void initState() {
    super.initState();
    _selectedId = demoMapPois.first.id;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _select(MapPoi poi) {
    setState(() => _selectedId = poi.id);
    _mapController.move(poi.position, _selectZoom);
  }

  Color _categoryColor(MapPoiCategory c, ColorScheme scheme) {
    return switch (c) {
      MapPoiCategory.police => const Color(0xFF1565C0),
      MapPoiCategory.fire => const Color(0xFFE65100),
      MapPoiCategory.hospital => const Color(0xFFC62828),
      MapPoiCategory.ambulance => const Color(0xFFAD1457),
      MapPoiCategory.community => scheme.primary,
    };
  }

  IconData _categoryIcon(MapPoiCategory c) {
    return switch (c) {
      MapPoiCategory.police => Icons.local_police_outlined,
      MapPoiCategory.fire => Icons.fire_truck_outlined,
      MapPoiCategory.hospital => Icons.local_hospital_outlined,
      MapPoiCategory.ambulance => Icons.medical_services_outlined,
      MapPoiCategory.community => Icons.groups_2_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 14,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: demoMapCenter,
                  initialZoom: 14,
                  minZoom: 3,
                  maxZoom: 19,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.coire.app',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final poi in demoMapPois)
                        Marker(
                          key: ValueKey(poi.id),
                          point: poi.position,
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          rotate: true,
                          child: GestureDetector(
                            onTap: () => _select(poi),
                            child: _PinBubble(
                              icon: _categoryIcon(poi.category),
                              color: _categoryColor(poi.category, scheme),
                              selected: poi.id == _selectedId,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SimpleAttributionWidget(
                    source: Text('OpenStreetMap'),
                    alignment: Alignment.bottomRight,
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.35),
                        ],
                      ),
                    ),
                    child: const SizedBox(height: 72),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: scheme.surface.withValues(alpha: 0.94),
                        elevation: 2,
                        shadowColor: Colors.black26,
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.near_me_outlined, size: 20, color: scheme.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'My Locality',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${widget.data.postcode} · ${widget.data.country}',
                                style: textTheme.labelLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                'Pins show emergency services and community assets nearby (demo area).',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        _LegendChip(
                          color: _categoryColor(MapPoiCategory.police, scheme),
                          label: 'Police',
                        ),
                        _LegendChip(
                          color: _categoryColor(MapPoiCategory.fire, scheme),
                          label: 'Fire',
                        ),
                        _LegendChip(
                          color: _categoryColor(MapPoiCategory.hospital, scheme),
                          label: 'Hospital',
                        ),
                        _LegendChip(
                          color: _categoryColor(MapPoiCategory.ambulance, scheme),
                          label: 'Ambulance',
                        ),
                        _LegendChip(
                          color: _categoryColor(MapPoiCategory.community, scheme),
                          label: 'Community',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Material(
          elevation: 6,
          shadowColor: Colors.black38,
          color: scheme.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.place_outlined, color: scheme.primary, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Services & resources in your area',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${demoMapPois.length} places',
                      style: textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 11,
          child: Container(
            color: scheme.surface,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: demoMapPois.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final poi = demoMapPois[index];
                final on = poi.id == _selectedId;
                final catColor = _categoryColor(poi.category, scheme);
                return Material(
                  color: on
                      ? scheme.primaryContainer.withValues(alpha: 0.5)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  elevation: on ? 1 : 0,
                  shadowColor: on ? scheme.primary.withValues(alpha: 0.2) : null,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _select(poi),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: catColor.withValues(alpha: 0.18),
                            foregroundColor: catColor,
                            child: Icon(_categoryIcon(poi.category), size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  poi.name,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  poi.category.label,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  poi.address,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                                ),
                                if (on) ...[
                                  const SizedBox(height: 14),
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),
                                  _DetailBlock(
                                    icon: Icons.phone_outlined,
                                    text: poi.phone,
                                  ),
                                  const SizedBox(height: 8),
                                  _DetailBlock(
                                    icon: Icons.schedule_outlined,
                                    text: poi.hours,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    poi.details,
                                    style: textTheme.bodyMedium?.copyWith(height: 1.45),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinBubble extends StatelessWidget {
  const _PinBubble({
    required this.icon,
    required this.color,
    required this.selected,
  });

  final IconData icon;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? color : color.withValues(alpha: 0.55),
          width: selected ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 23),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35),
          ),
        ),
      ],
    );
  }
}
