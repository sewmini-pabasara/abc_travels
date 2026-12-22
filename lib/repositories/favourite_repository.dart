import 'package:cloud_firestore/cloud_firestore.dart';

/// Favourite places stored at users/{uid}/favourites/{destinationId}.
class FavouriteRepository {
  final CollectionReference<Map<String, dynamic>> _col;

  FavouriteRepository(String uid)
      : _col = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('favourites');

  Stream<Set<String>> watchIds() =>
      _col.snapshots().map((s) => s.docs.map((d) => d.id).toSet());

  Future<void> add(String destinationId) => _col
      .doc(destinationId)
      .set({'savedAt': FieldValue.serverTimestamp()});

  Future<void> remove(String destinationId) => _col.doc(destinationId).delete();
}
