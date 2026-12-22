import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/profile_repository.dart';

/// Thin wrapper around Firebase Authentication.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authState => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(cred.user!.uid)
        .set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await cred.user?.reload();
  }

  Future<void> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    await _syncEmail(cred.user);
  }

  /// Keeps the email in the users/{uid} document the same as the login
  /// email. After an email change is confirmed, the user logs in with the
  /// new address and this updates Firestore too.
  Future<void> _syncEmail(User? user) async {
    final email = user?.email;
    if (user == null || email == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'email': email}, SetOptions(merge: true));
    } catch (_) {
      // Not critical: login still succeeds.
    }
  }

  Future<void> logout() => _auth.signOut();

  Future<void> updateName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.updateDisplayName(name);
    await user.reload();
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({'name': name}, SetOptions(merge: true));
  }

  /// Confirms the user's identity with their current password.
  /// Firebase only allows sensitive changes (password, account deletion)
  /// after a recent login, so we re-authenticate first instead of asking the
  /// user to log out and in again.
  Future<User> _reauthenticate(String currentPassword) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    final credential =
    EmailAuthProvider.credential(email: email, password: currentPassword);
    await user.reauthenticateWithCredential(credential);
    return user;
  }

  /// Changes the password after checking the current one.
  Future<void> changePassword(String currentPassword, String newPassword) async {
    final user = await _reauthenticate(currentPassword);
    await user.updatePassword(newPassword);
  }

  /// Starts an email change.
  /// Firebase sends a confirmation link to [newEmail]; the login email only
  /// changes after the user clicks it, so a typo can never lock them out.
  /// After confirming, Firebase signs the user out and they log in with the
  /// new address.
  Future<void> changeEmail(String currentPassword, String newEmail) async {
    final user = await _reauthenticate(currentPassword);
    await user.verifyBeforeUpdateEmail(newEmail.trim());
  }

  /// Sends a verification link to the current email address.
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    await user.sendEmailVerification();
  }

  /// Reloads the user from Firebase (e.g. after verifying the email in the
  /// browser). Returns true if the email is now verified.
  Future<bool> reloadUser() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// Permanently deletes the account and all of the user's data.
  /// Order matters: the Firestore data is deleted while the user is still
  /// signed in (the security rules only allow the owner to delete it), then
  /// the Firebase Auth account itself.
  Future<void> deleteAccount(String currentPassword) async {
    final user = await _reauthenticate(currentPassword);
    await ProfileRepository(user.uid).deleteAllData();
    await user.delete();
  }

  /// Converts Firebase error codes into friendly messages.
  static String messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'network-request-failed':
        return 'No internet connection. Please connect and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'requires-recent-login':
        return 'For your security, please log out, log in again and retry.';
      case 'user-mismatch':
      case 'no-current-user':
        return 'Your session has expired. Please log in again.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}