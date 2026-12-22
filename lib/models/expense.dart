import 'package:cloud_firestore/cloud_firestore.dart';

/// A single travel expense belonging to a trip.
class Expense {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;

  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  factory Expense.fromMap(String id, Map<String, dynamic> m) => Expense(
        id: id,
        title: m['title'] ?? '',
        category: m['category'] ?? 'Other',
        amount: (m['amount'] ?? 0).toDouble(),
        date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'amount': amount,
        'date': Timestamp.fromDate(date),
      };
}
