import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/seed_data.dart';
import '../models/destination.dart';

/// A snapshot of destinations plus whether it came from the offline cache.
class DestinationFeed {
  final List<Destination> items;
  final bool fromCache;
  const DestinationFeed(this.items, this.fromCache);
}

class DestinationRepository {
  final CollectionReference<Map<String, dynamic>> _col =
  FirebaseFirestore.instance.collection('destinations');

  /// Live stream. Firestore persistence serves cached data when offline.
  Stream<DestinationFeed> watch() => _col
      .orderBy('name')
      .snapshots(includeMetadataChanges: true)
      .map((s) => DestinationFeed(
    s.docs.map((d) => Destination.fromMap(d.id, d.data())).toList(),
    s.metadata.isFromCache,
  ));

  /// Uploads any bundled destinations that are not yet in Firestore.
  ///
  /// On a fresh database this uploads everything; on an existing database it
  /// only adds the new places (e.g. those added in a later app version), so
  /// documents already in Firestore are never overwritten. Only new documents
  /// are created, which matches the `allow create` rule in firestore.rules.
  Future<void> syncSeedData() async {
    try {
      // Read from the server so we compare against the real collection,
      // not a partial offline cache.
      final snap = await _col.get(const GetOptions(source: Source.server));
      final existingIds = snap.docs.map((d) => d.id).toSet();

      final missing = SeedData.destinations
          .where((d) => !existingIds.contains(d.id))
          .toList();
      if (missing.isEmpty) return;

      final batch = FirebaseFirestore.instance.batch();
      for (final d in missing) {
        batch.set(_col.doc(d.id), d.toMap());
      }
      await batch.commit();
    } catch (_) {
      // Offline or permission problem: the view model still merges in the
      // bundled SeedData, so every place is visible regardless.
    }
  }
}