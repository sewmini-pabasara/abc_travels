import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Base class for view models whose data belongs to the signed-in user.
abstract class UserScopedViewModel extends ChangeNotifier {
  StreamSubscription<User?>? _authSub;
  String? _uid;

  String? get uid => _uid;

  UserScopedViewModel(Stream<User?> authState) {
    _authSub = authState.listen((user) {
      if (user?.uid == _uid) return;
      _uid = user?.uid;
      onUserChanged(_uid);
    });
  }

  void onUserChanged(String? uid);

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
