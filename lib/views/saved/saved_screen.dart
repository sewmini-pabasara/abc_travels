import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/destination_view_model.dart';
import '../../viewmodels/favourite_view_model.dart';
import '../../widgets/common_widgets.dart';
import '../explore/destination_detail_screen.dart';

/// Favourite places. Works offline thanks to Firestore's local cache.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dest = context.watch<DestinationViewModel>();
    final fav = context.watch<FavouriteViewModel>();
    final saved = dest.all.where((d) => fav.isFav(d.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: saved.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border,
              title: 'Nothing saved yet',
              message: 'Tap the heart on a destination to save it here.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                OfflineBanner(show: dest.fromCache),
                for (final d in saved)
                  DestinationCard(
                    destination: d,
                    isFavourite: true,
                    onFavourite: () => fav.toggle(d.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            DestinationDetailScreen(destinationId: d.id),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
