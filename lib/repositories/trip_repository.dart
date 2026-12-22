import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/expense.dart';
import '../models/trip.dart';

class TripFeed {
  final List<Trip> trips;
  final bool fromCache;
  const TripFeed(this.trips, this.fromCache);
}

/// Trips at users/{uid}/trips/{tripId}, expenses in a sub-collection.
class TripRepository {
  final CollectionReference<Map<String, dynamic>> _col;

  TripRepository(String uid)
      : _col = FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('trips');

  Stream<TripFeed> watchTrips() => _col
      .orderBy('startDate')
      .snapshots(includeMetadataChanges: true)
      .map((s) => TripFeed(
    s.docs.map((d) => Trip.fromMap(d.id, d.data())).toList(),
    s.metadata.isFromCache,
  ));

  /// Creates (empty id) or updates a trip.
  Future<void> save(Trip trip) {
    final ref = trip.id.isEmpty ? _col.doc() : _col.doc(trip.id);
    return ref.set(trip.toMap());
  }

  /// Deletes a trip AND all of its expenses.
  Future<void> delete(String tripId) async {
    final tripDelete = _col.doc(tripId).delete();

    final expenses = await _expenses(tripId).get();
    if (expenses.docs.isNotEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in expenses.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await tripDelete;
  }

  // ---- expenses ----
  CollectionReference<Map<String, dynamic>> _expenses(String tripId) =>
      _col.doc(tripId).collection('expenses');

  Stream<List<Expense>> watchExpenses(String tripId) => _expenses(tripId)
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Expense.fromMap(d.id, d.data())).toList());

  Future<void> addExpense(String tripId, Expense e) =>
      _expenses(tripId).doc().set(e.toMap());

  Future<void> deleteExpense(String tripId, String expenseId) =>
      _expenses(tripId).doc(expenseId).delete();
}