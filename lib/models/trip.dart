import 'package:cloud_firestore/cloud_firestore.dart';

/// A user trip. [itinerary] maps a day number ("1", "2", ...) to the ids of
/// the destinations planned for that day.
class Trip {
  final String id;
  final String title;
  final String notes;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final Map<String, List<String>> itinerary;

  const Trip({
    required this.id,
    required this.title,
    this.notes = '',
    required this.startDate,
    required this.endDate,
    this.budget = 0,
    this.itinerary = const {},
  });

  int get days => endDate.difference(startDate).inDays + 1;

  factory Trip.fromMap(String id, Map<String, dynamic> m) {
    final raw = (m['itinerary'] as Map?) ?? {};
    return Trip(
      id: id,
      title: m['title'] ?? '',
      notes: m['notes'] ?? '',
      startDate: (m['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (m['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      budget: (m['budget'] ?? 0).toDouble(),
      itinerary: raw.map(
        (k, v) => MapEntry(k.toString(), List<String>.from(v as List)),
      ),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'notes': notes,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'budget': budget,
        'itinerary': itinerary,
      };

  Trip copyWith({
    String? title,
    String? notes,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    Map<String, List<String>>? itinerary,
  }) =>
      Trip(
        id: id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        budget: budget ?? this.budget,
        itinerary: itinerary ?? this.itinerary,
      );
}
