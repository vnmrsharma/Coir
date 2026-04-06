import 'package:latlong2/latlong.dart';

/// A pinned place on the dashboard map (emergency or community).
enum MapPoiCategory {
  police,
  fire,
  hospital,
  ambulance,
  community,
}

extension MapPoiCategoryX on MapPoiCategory {
  String get label => switch (this) {
        MapPoiCategory.police => 'Police',
        MapPoiCategory.fire => 'Fire & rescue',
        MapPoiCategory.hospital => 'Hospital',
        MapPoiCategory.ambulance => 'Ambulance',
        MapPoiCategory.community => 'Community resource',
      };
}

class MapPoi {
  const MapPoi({
    required this.id,
    required this.name,
    required this.category,
    required this.position,
    required this.address,
    required this.phone,
    required this.hours,
    required this.details,
  });

  final String id;
  final String name;
  final MapPoiCategory category;
  final LatLng position;
  final String address;
  final String phone;
  final String hours;
  final String details;
}
