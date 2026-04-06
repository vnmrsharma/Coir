// Demo copy for community disaster readiness (replace with live data later).

class CommunityNeed {
  const CommunityNeed({
    required this.title,
    required this.summary,
    required this.tips,
  });

  final String title;
  final String summary;
  final List<String> tips;
}

const List<CommunityNeed> communityDisasterNeeds = [
  CommunityNeed(
    title: 'Water & hygiene',
    summary:
        'Plan for several litres per person per day, plus hand washing and sanitation if taps fail.',
    tips: [
      'Store drinking water in clean, sealed containers; rotate every 6 months.',
      'Know who has bulk storage or a rainwater system in your patch.',
      'Agree a neighbourhood boil-water or filtration contact if supplies are questionable.',
    ],
  ),
  CommunityNeed(
    title: 'Power & warmth',
    summary:
        'Extended outages need safe backup power and a plan for vulnerable homes.',
    tips: [
      'Map who keeps a generator, inverter, or large power bank — and fuel safety rules.',
      'Share extension cords and power strips only where electrically safe.',
      'Check on neighbours who rely on powered medical devices.',
    ],
  ),
  CommunityNeed(
    title: 'Food & cooking',
    summary:
        'Community stocks and camp-style cooking reduce duplicate panic buying.',
    tips: [
      'Pool long-life food lists and dietary needs (allergies, halal, kosher, etc.).',
      'Identify a gas camping stove or BBQ host who can cook for several households.',
      'One shared “community kettle” hour can save fuel and lift morale.',
    ],
  ),
  CommunityNeed(
    title: 'Comms & coordination',
    summary:
        'When mobile networks clog, radios and runners keep the mesh informed.',
    tips: [
      'Designate a WhatsApp or Signal group plus a paper phone tree for elders.',
      'Note who has PMR446, amateur radio, or satellite messengers.',
      'Pick two meet points: one nearby, one further if the area is evacuated.',
    ],
  ),
  CommunityNeed(
    title: 'Health & first response',
    summary:
        'Trained neighbours shorten the gap before professional help arrives.',
    tips: [
      'List certified first aiders, mental health first aiders, and paediatric experience.',
      'Share locations of defibrillators and who carries a trauma kit.',
      'Keep a printed list of pharmacies, GPs, and vulnerable residents (with consent).',
    ],
  ),
  CommunityNeed(
    title: 'Tools & mobility',
    summary:
        'Clearing debris, towing, and supply runs often need shared gear and vehicles.',
    tips: [
      'Track chainsaws, 4×4s, roof ladders, and wheelbarrows willing to be borrowed.',
      'Agree fuel sharing and who is insured to operate power tools.',
      'Plan for pet transport and child seats if evacuation routes open.',
    ],
  ),
];

class NeighbourCapability {
  const NeighbourCapability({
    required this.label,
    required this.resources,
    required this.note,
  });

  /// Display label, e.g. first name + rough area (demo).
  final String label;
  final List<String> resources;
  final String note;
}

/// Example of how different households complement each other (demo).
const List<NeighbourCapability> demoNeighbourCapabilities = [
  NeighbourCapability(
    label: 'Alex · your postcode',
    resources: [
      'Portable generator (2 kW)',
      '20 L fuel stored safely',
      'Extension reels for sharing',
    ],
    note: 'Happy to run cables to two adjacent homes for a few hours at a time.',
  ),
  NeighbourCapability(
    label: 'Jordan · 2 streets over',
    resources: [
      'Water butt + filtration bottles',
      'Camping stove + large gas bottle',
      'Cool boxes for insulin neighbours',
    ],
    note: 'Can refill containers after rain events; prioritises medical needs.',
  ),
  NeighbourCapability(
    label: 'Sam · corner terrace',
    resources: [
      'Amateur radio licence',
      'Battery bank + solar panel',
      'Bike trailer for supply runs',
    ],
    note: 'Offers hourly radio nets if mobile data is down.',
  ),
  NeighbourCapability(
    label: 'Riley · block of flats',
    resources: [
      'Advanced first aid',
      'Defib trained',
      'Spare warm clothing bundles',
    ],
    note: 'Point of contact for checking on elderly on floors 3–5.',
  ),
  NeighbourCapability(
    label: 'Taylor · near high street',
    resources: [
      'Pickup truck',
      'Chainsaw + PPE',
      'Sandbags from last flood season',
    ],
    note: 'Can help clear fallen branches on shared access roads.',
  ),
];
