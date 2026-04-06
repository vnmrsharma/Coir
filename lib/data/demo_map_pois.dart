import 'package:latlong2/latlong.dart';

import '../models/map_poi.dart';

/// Demo pins near central London. Replace with geocoded data from your API.
final LatLng demoMapCenter = LatLng(51.50735, -0.12776);

final List<MapPoi> demoMapPois = [
  const MapPoi(
    id: 'pol-1',
    name: 'Charing Cross Police Station',
    category: MapPoiCategory.police,
    position: LatLng(51.50715, -0.12595),
    address: 'Agard St, London WC2N 6NS',
    phone: '101 (non-emergency) · 999 emergency',
    hours: 'Front desk: typically 24/7; call ahead for visitor hours',
    details:
        'Local response and community safety. Use 999 for crimes in progress or immediate danger.',
  ),
  const MapPoi(
    id: 'fire-1',
    name: 'Soho Fire Station',
    category: MapPoiCategory.fire,
    position: LatLng(51.51312, -0.13142),
    address: '19 Polish Pl, London W1F 7QB',
    phone: '999 emergency · 111 non-emergency NHS',
    hours: 'Crew on rotation — emergencies only at station',
    details:
        'Firefighting, rescue, and some medical co-response. Community safety visits by arrangement.',
  ),
  const MapPoi(
    id: 'hos-1',
    name: "St Thomas' Hospital (Emergency)",
    category: MapPoiCategory.hospital,
    position: LatLng(51.49888, -0.11961),
    address: "Westminster Bridge Rd, London SE1 7EH",
    phone: '020 7188 7188 · 999 for life-threatening emergencies',
    hours: 'A&E: 24/7',
    details:
        'Major trauma and emergency department. For urgent non-life-threatening care, consider NHS 111.',
  ),
  const MapPoi(
    id: 'amb-1',
    name: 'Waterloo Ambulance Station',
    category: MapPoiCategory.ambulance,
    position: LatLng(51.50045, -0.11382),
    address: 'Waterloo Rd area (demo location)',
    phone: '999 emergency · 111 urgent advice',
    hours: '999: 24/7',
    details:
        'Ambulance dispatch hub serving central London. Do not attend unless directed.',
  ),
  const MapPoi(
    id: 'com-1',
    name: 'Covent Garden Community Hub',
    category: MapPoiCategory.community,
    position: LatLng(51.51195, -0.12401),
    address: 'Neal St area community space (demo)',
    phone: 'Hub line: 020 0000 0000 (demo)',
    hours: 'Mon–Sat 9:00–18:00',
    details:
        'Warm space, kettle, charging points, and volunteer coordinators during severe weather or outages.',
  ),
  const MapPoi(
    id: 'com-2',
    name: 'West End Food Bank (demo)',
    category: MapPoiCategory.community,
    position: LatLng(51.51542, -0.14192),
    address: 'Distribution point — demo coordinates',
    phone: 'Referral via local agencies',
    hours: 'Wed & Fri 12:00–15:00',
    details:
        'Emergency food parcels; voucher or referral usually required. Good neighbour drop-off point.',
  ),
  const MapPoi(
    id: 'com-3',
    name: 'Public access defibrillator',
    category: MapPoiCategory.community,
    position: LatLng(51.5033, -0.1195),
    address: 'Riverside walkway cabinet (demo)',
    phone: '999 — ask for ambulance + unlock code if needed',
    hours: 'Outdoor cabinet: 24/7',
    details:
        'AED for cardiac arrest. Call 999 first; dispatcher can guide CPR and cabinet access.',
  ),
];
