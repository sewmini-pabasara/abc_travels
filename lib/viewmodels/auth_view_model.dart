import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Handles login, registration and profile updates with loading/error state.
class AuthViewModel extends ChangeNotifier {
  final AuthService _auth;
  bool loading = false;
  String? error;

  AuthViewModel(this._auth);

  /// Runs [action] with loading/error handling.
  /// [wrongPasswordMessage] replaces the usual "Incorrect email or password"
  /// text on screens where the user only typed their current password.
  Future<bool> _run(Future<void> Function() action,
      {String? wrongPasswordMessage}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      final wrongPassword =
          e.code == 'wrong-password' || e.code == 'invalid-credential';
      error = wrongPassword && wrongPasswordMessage != null
          ? wrongPasswordMessage
          : AuthService.messageFor(e);
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) =>
      _run(() => _auth.login(email, password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _auth.register(name, email, password));

  Future<bool> updateName(String name) => _run(() => _auth.updateName(name));

  Future<bool> changePassword(String current, String newPassword) => _run(
        () => _auth.changePassword(current, newPassword),
    wrongPasswordMessage: 'Your current password is incorrect.',
  );

  Future<bool> deleteAccount(String currentPassword) => _run(
        () => _auth.deleteAccount(currentPassword),
    wrongPasswordMessage: 'Incorrect password. Your account was not deleted.',
  );

  Future<bool> changeEmail(String currentPassword, String newEmail) => _run(
        () => _auth.changeEmail(currentPassword, newEmail),
    wrongPasswordMessage: 'Your password is incorrect.',
  );

  Future<bool> sendEmailVerification() =>
      _run(() => _auth.sendEmailVerification());

  /// Checks again whether the email has been verified.
  Future<bool> refreshEmailVerified() async {
    var verified = false;
    await _run(() async {
      verified = await _auth.reloadUser();
    });
    return verified;
  }

  Future<void> logout() => _auth.logout();
}