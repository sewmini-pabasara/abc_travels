import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../viewmodels/trip_view_model.dart';
import '../../widgets/common_widgets.dart';
import 'delete_trip_dialog.dart';
import 'trip_detail_screen.dart';
import 'trip_form_screen.dart';

/// List of the user's trips (create / open / delete).
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const TripFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
          ? EmptyState(
          icon: Icons.error_outline,
          title: 'Something went wrong',
          message: vm.error!)
          : vm.trips.isEmpty
          ? const EmptyState(
        icon: Icons.luggage_outlined,
        title: 'No trips yet',
        message: 'Tap "New trip" to start planning.',
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OfflineBanner(show: vm.fromCache),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Tip: swipe a trip left, or tap \u22EE, to delete it.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final t in vm.trips)
            Dismissible(
              key: ValueKey(t.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.red,
                child:
                const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (_) =>
                  confirmDeleteTrip(context, t.title),
              onDismissed: (_) =>
                  _delete(context, vm, t.id, t.title),
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                      child: Icon(Icons.luggage)),
                  title: Text(t.title),
                  subtitle: Text(
                      '${formatDate(t.startDate)} - ${formatDate(t.endDate)}\n'
                          '${t.days} day(s) | Budget ${formatLkr(t.budget)}'),
                  isThreeLine: true,
                  // Menu with Edit / Delete for each trip.
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Trip options',
                    onSelected: (action) async {
                      if (action == 'edit') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                TripFormScreen(trip: t),
                          ),
                        );
                      } else if (action == 'delete') {
                        if (await confirmDeleteTrip(
                            context, t.title) &&
                            context.mounted) {
                          _delete(context, vm, t.id, t.title);
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_rounded),
                          title: Text('Edit'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_rounded,
                              color: Colors.red),
                          title: Text('Delete',
                              style:
                              TextStyle(color: Colors.red)),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) =>
                            TripDetailScreen(tripId: t.id)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Deletes the trip and tells the user whether it worked.
  Future<void> _delete(
      BuildContext context, TripViewModel vm, String id, String title) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await vm.deleteTrip(id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(ok ? '"$title" deleted' : 'Could not delete the trip'),
      ));
  }
}