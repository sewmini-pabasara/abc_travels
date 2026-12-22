import 'dart:async';


import '../core/utils.dart';
import '../repositories/favourite_repository.dart';
import 'user_scoped_view_model.dart';

/// Tracks the ids of the user's saved destinations.
class FavouriteViewModel extends UserScopedViewModel {
  FavouriteRepository? _repo;
  StreamSubscription<Set<String>>? _sub;
  Set<String> ids = {};

  FavouriteViewModel(super.authState);

  @override
  void onUserChanged(String? uid) {
    _sub?.cancel();
    _repo = null;
    ids = {};
    notifyListeners();
    if (uid == null) return;
    _repo = FavouriteRepository(uid);
    _sub = _repo!.watchIds().listen((value) {
      ids = value;
      notifyListeners();
    });
  }

  bool isFav(String id) => ids.contains(id);

  Future<void> toggle(String id) async {
    final repo = _repo;
    if (repo == null) return;
    await queued(isFav(id) ? repo.remove(id) : repo.add(id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
