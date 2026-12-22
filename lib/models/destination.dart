/// A tourist destination / attraction (stored in Firestore `destinations`).
class Destination {
  final String id;
  final String name;
  final String district;
  final String category;
  final String description;
  final double entryFeeLkr;
  final String openingHours;

  /// Official body that publishes [openingHours], e.g. "Central Cultural
  /// Fund (ccf.gov.lk)". Empty when no official hours are published.
  final String hoursSource;

  /// Structured hours for the "Open now" badge, in minutes since midnight
  /// (e.g. 7:00 AM = 420, 5:00 PM = 1020). Null = no structured hours, so
  /// no badge is shown.
  final int? openMin;
  final int? closeMin;

  /// Different closing time on Saturday and Sunday (e.g. Lotus Tower).
  final int? closeMinWeekend;

  /// Public places with no gate (beaches, viewpoints): always open.
  final bool openAllDay;
  final String imageUrl;
  final double lat;
  final double lng;

  const Destination({
    required this.id,
    required this.name,
    required this.district,
    required this.category,
    required this.description,
    required this.entryFeeLkr,
    required this.openingHours,
    this.hoursSource = '',
    this.openMin,
    this.closeMin,
    this.closeMinWeekend,
    this.openAllDay = false,
    required this.imageUrl,
    required this.lat,
    required this.lng,
  });

  factory Destination.fromMap(String id, Map<String, dynamic> m) => Destination(
    id: id,
    name: m['name'] ?? '',
    district: m['district'] ?? '',
    category: m['category'] ?? 'Other',
    description: m['description'] ?? '',
    entryFeeLkr: (m['entryFeeLkr'] ?? 0).toDouble(),
    openingHours: m['openingHours'] ?? '',
    hoursSource: m['hoursSource'] ?? '',
    openMin: (m['openMin'] as num?)?.toInt(),
    closeMin: (m['closeMin'] as num?)?.toInt(),
    closeMinWeekend: (m['closeMinWeekend'] as num?)?.toInt(),
    openAllDay: m['openAllDay'] ?? false,
    imageUrl: m['imageUrl'] ?? '',
    lat: (m['lat'] ?? 0).toDouble(),
    lng: (m['lng'] ?? 0).toDouble(),
  );

  /// True when the opening hours come from an official source.
  bool get hasOfficialHours => hoursSource.isNotEmpty;

  /// True when the place has no entry fee.
  bool get isFree => entryFeeLkr <= 0;

  /// Returns a copy with some fields changed (objects stay immutable).
  Destination copyWith({String? imageUrl}) => Destination(
    id: id,
    name: name,
    district: district,
    category: category,
    description: description,
    entryFeeLkr: entryFeeLkr,
    openingHours: openingHours,
    hoursSource: hoursSource,
    openMin: openMin,
    closeMin: closeMin,
    closeMinWeekend: closeMinWeekend,
    openAllDay: openAllDay,
    imageUrl: imageUrl ?? this.imageUrl,
    lat: lat,
    lng: lng,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'district': district,
    'category': category,
    'description': description,
    'entryFeeLkr': entryFeeLkr,
    'openingHours': openingHours,
    'hoursSource': hoursSource,
    'openMin': openMin,
    'closeMin': closeMin,
    'closeMinWeekend': closeMinWeekend,
    'openAllDay': openAllDay,
    'imageUrl': imageUrl,
    'lat': lat,
    'lng': lng,
  };
}