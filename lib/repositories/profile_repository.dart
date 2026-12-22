import 'package:cloud_firestore/cloud_firestore.dart';

/// The user's profile document at users/{uid}.
///
/// The profile photo is stored as a small compressed JPEG encoded in base64
/// inside this document (field `photoBase64`). This keeps the photo
/// available offline through Firestore's cache and needs no extra Firebase
/// product. The image is resized before saving, so it stays far below
/// Firestore's 1 MiB document limit.
class ProfileRepository {
  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  ProfileRepository(this.uid);

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('users').doc(uid);

  /// Live base64 photo (null when the user has no photo).
  Stream<String?> watchPhoto() =>
      _doc.snapshots().map((s) => s.data()?['photoBase64'] as String?);

  Future<void> savePhoto(String base64Jpeg) => _doc.set({
    'photoBase64': base64Jpeg,
    'photoUpdatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  Future<void> removePhoto() => _doc.set({
    'photoBase64': FieldValue.delete(),
    'photoUpdatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  /// Deletes everything the user stored: trips (with their expenses),
  /// favourites and the profile document. Used when deleting the account.
  ///
  /// Firestore does not delete sub-collections automatically, so each one is
  /// removed explicitly. Writes are grouped in batches of up to 400
  /// (Firestore allows 500 per batch).
  Future<void> deleteAllData() async {
    final refs = <DocumentReference>[];

    final trips = await _doc.collection('trips').get();
    for (final trip in trips.docs) {
      final expenses = await trip.reference.collection('expenses').get();
      refs.addAll(expenses.docs.map((e) => e.reference));
      refs.add(trip.reference);
    }

    final favourites = await _doc.collection('favourites').get();
    refs.addAll(favourites.docs.map((f) => f.reference));
    refs.add(_doc);

    for (var i = 0; i < refs.length; i += 400) {
      final batch = _db.batch();
      for (final ref in refs.skip(i).take(400)) {
        batch.delete(ref);
      }
      await batch.commit();
    }
  }
}