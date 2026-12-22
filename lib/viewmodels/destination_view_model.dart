import 'dart:async';


import '../core/seed_data.dart';
import '../core/utils.dart';
import '../models/destination.dart';
import '../repositories/destination_repository.dart';
import 'user_scoped_view_model.dart';

/// Holds all destinations plus the search / filter state of the Explore tab.
class DestinationViewModel extends UserScopedViewModel {
  final DestinationRepository _repo = DestinationRepository();
  StreamSubscription<DestinationFeed>? _sub;

  List<Destination> _all = SeedData.destinations;
  bool fromCache = false;
  bool loading = true;
  String? error;

  // filter state
  String query = '';
  String? category;
  String? district;
  double maxFee = kFeeSliderMax;
  bool freeOnly = false; // "Free entry" chip

  DestinationViewModel(super.authState);

  @override
  void onUserChanged(String? uid) {
    _sub?.cancel();
    if (uid == null) return;
    _repo.syncSeedData();
    _sub = _repo.watch().listen((feed) {
      // Firestore data wins; bundled places not yet uploaded (offline or
      // first run) are merged in so the list is always complete.
      _all = _mergeWithSeed(feed.items);
      fromCache = feed.fromCache;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (_) {
      error = 'Could not load destinations.';
      loading = false;
      notifyListeners();
    });
  }

  /// Combines Firestore destinations with the bundled (SeedData) ones,
  /// using a Map keyed by id so there are no duplicates. Sorted by name.
  ///
  /// For places that exist in both, the bundled copy wins: it ships with the
  /// app and holds the latest checked information (official opening hours,
  /// sources, images).
  List<Destination> _mergeWithSeed(List<Destination> remote) {
    final byId = <String, Destination>{
      for (final d in remote) d.id: d,
      for (final d in SeedData.destinations) d.id: d, // bundled copy wins
    };
    return byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  List<Destination> get all => _all;
  List<Destination> get popular => _all.take(6).toList();

  List<String> get categories =>
      (_all.map((d) => d.category).toSet().toList()..sort());
  List<String> get districts =>
      (_all.map((d) => d.district).toSet().toList()..sort());

  Destination? byId(String id) {
    for (final d in _all) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Destinations matching the current search text and filters.
  List<Destination> get filtered {
    final q = query.trim().toLowerCase();
    return _all.where((d) {
      final matchesText = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.district.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q);
      final matchesCategory = category == null || d.category == category;
      final matchesDistrict = district == null || d.district == district;
      final matchesFee = maxFee >= kFeeSliderMax || d.entryFeeLkr <= maxFee;
      final matchesFree = !freeOnly || d.isFree;
      return matchesText &&
          matchesCategory &&
          matchesDistrict &&
          matchesFee &&
          matchesFree;
    }).toList();
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setCategory(String? v) {
    category = v;
    notifyListeners();
  }

  void setDistrict(String? v) {
    district = v;
    notifyListeners();
  }

  void setMaxFee(double v) {
    maxFee = v;
    notifyListeners();
  }

  /// Shows only places with no entry fee. Free and cultural places are easy
  /// to miss in commercial travel apps (report gap 5), so this filter puts
  /// them one tap away.
  void setFreeOnly(bool v) {
    freeOnly = v;
    notifyListeners();
  }

  /// Number of free places, shown on the "Free entry" chip.
  int get freeCount => _all.where((d) => d.isFree).length;

  void clearFilters() {
    query = '';
    category = null;
    district = null;
    maxFee = kFeeSliderMax;
    freeOnly = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}