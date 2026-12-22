import 'dart:async';


import '../core/utils.dart';
import '../models/expense.dart';
import '../models/trip.dart';
import '../repositories/trip_repository.dart';
import 'user_scoped_view_model.dart';

/// Trips, itinerary editing and budget / expense tracking.
class TripViewModel extends UserScopedViewModel {
  TripRepository? _repo;
  StreamSubscription<TripFeed>? _sub;

  List<Trip> trips = [];
  bool fromCache = false;
  bool loading = true;
  String? error;

  TripViewModel(super.authState);

  @override
  void onUserChanged(String? uid) {
    _sub?.cancel();
    _repo = null;
    trips = [];
    loading = uid != null;
    notifyListeners();
    if (uid == null) return;
    _repo = TripRepository(uid);
    _sub = _repo!.watchTrips().listen((feed) {
      trips = feed.trips;
      fromCache = feed.fromCache;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (_) {
      error = 'Could not load your trips.';
      loading = false;
      notifyListeners();
    });
  }

  Trip? byId(String id) {
    for (final t in trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Trips that have not ended yet.
  List<Trip> get upcoming {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return trips.where((t) => !t.endDate.isBefore(today)).toList();
  }

  // ---- trip CRUD ----
  Future<void> saveTrip(Trip trip) async {
    final repo = _repo;
    if (repo != null) await queued(repo.save(trip));
  }

  /// Deletes a trip and its expenses. Returns false if it failed.
  ///
  /// The trip is removed from [trips] immediately (optimistic update) so the
  /// swipe-to-delete list never shows a trip that was already swiped away.
  /// If the delete fails, the trip is put back.
  Future<bool> deleteTrip(String id) async {
    final repo = _repo;
    if (repo == null) return false;
    final previous = trips;
    trips = trips.where((t) => t.id != id).toList();
    notifyListeners();
    try {
      await queued(repo.delete(id));
      return true;
    } catch (_) {
      trips = previous;
      notifyListeners();
      return false;
    }
  }

  // ---- itinerary ----
  Map<String, List<String>> _copyItinerary(Trip t) => {
    for (final e in t.itinerary.entries) e.key: List<String>.from(e.value),
  };

  Future<void> addDestination(Trip trip, int day, String destinationId) {
    final map = _copyItinerary(trip);
    final list = map.putIfAbsent('$day', () => []);
    if (!list.contains(destinationId)) list.add(destinationId);
    return saveTrip(trip.copyWith(itinerary: map));
  }

  Future<void> removeDestination(Trip trip, int day, String destinationId) {
    final map = _copyItinerary(trip);
    map['$day']?.remove(destinationId);
    return saveTrip(trip.copyWith(itinerary: map));
  }

  // ---- budget / expenses ----
  Future<void> updateBudget(Trip trip, double budget) =>
      saveTrip(trip.copyWith(budget: budget));

  Stream<List<Expense>> watchExpenses(String tripId) =>
      _repo?.watchExpenses(tripId) ?? Stream.value(const <Expense>[]);

  Future<void> addExpense(String tripId, Expense e) async {
    final repo = _repo;
    if (repo != null) await queued(repo.addExpense(tripId, e));
  }

  Future<void> deleteExpense(String tripId, String expenseId) async {
    final repo = _repo;
    if (repo != null) await queued(repo.deleteExpense(tripId, expenseId));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}