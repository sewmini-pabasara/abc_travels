import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/trip.dart';
import '../../viewmodels/destination_view_model.dart';
import '../../viewmodels/trip_view_model.dart';
import '../../widgets/common_widgets.dart';
import '../explore/destination_detail_screen.dart';
import 'budget_screen.dart';
import 'delete_trip_dialog.dart';
import 'trip_form_screen.dart';

/// Trip overview with a day-by-day itinerary.
class TripDetailScreen extends StatelessWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    final tripVm = context.watch<TripViewModel>();
    final destVm = context.watch<DestinationViewModel>();
    final trip = tripVm.byId(tripId);

    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.luggage_outlined,
          title: 'Trip not found',
          message: 'It may have been deleted.',
        ),
      );
    }

    // Estimated entry fees for everything in the itinerary.
    double fees = 0;
    for (final ids in trip.itinerary.values) {
      for (final id in ids) {
        fees += destVm.byId(id)?.entryFeeLkr ?? 0;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => TripFormScreen(trip: trip))),
          ),
          IconButton(
            tooltip: 'Delete trip',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _deleteTrip(context, trip.id, trip.title),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      '${formatDate(trip.startDate)} - ${formatDate(trip.endDate)} (${trip.days} days)',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text('Budget: ${formatLkr(trip.budget)}'),
                  Text('Estimated entry fees: ${formatLkr(fees)}'),
                  if (trip.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(trip.notes),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.account_balance_wallet),
                    label: const Text('Budget & expenses'),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => BudgetScreen(tripId: trip.id))),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Itinerary', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (int day = 1; day <= trip.days; day++)
            _DayCard(trip: trip, day: day),
        ],
      ),
    );
  }

  /// Confirms, closes this screen, then deletes the trip.
  ///
  /// leave the screen first so it never rebuilds with a missing trip
  /// (which would briefly show "Trip not found").
  Future<void> _deleteTrip(
      BuildContext context, String id, String title) async {
    final vm = context.read<TripViewModel>();
    if (!await confirmDeleteTrip(context, title)) return;
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final ok = await vm.deleteTrip(id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(ok ? '"$title" deleted' : 'Could not delete the trip'),
      ));
  }
}

class _DayCard extends StatelessWidget {
  final Trip trip;
  final int day;
  const _DayCard({required this.trip, required this.day});

  @override
  Widget build(BuildContext context) {
    final destVm = context.read<DestinationViewModel>();
    final tripVm = context.read<TripViewModel>();
    final ids = trip.itinerary['$day'] ?? const <String>[];
    final date = trip.startDate.add(Duration(days: day - 1));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Day $day - ${formatDate(date)}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            if (ids.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text('Nothing planned yet.'),
              ),
            for (final id in ids)
              Builder(builder: (context) {
                final d = destVm.byId(id);
                return ListTile(
                  dense: true,
                  leading: Icon(categoryIcon(d?.category ?? '')),
                  title: Text(d?.name ?? 'Unknown place'),
                  subtitle: d == null ? null : Text(d.district),
                  onTap: d == null
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          DestinationDetailScreen(destinationId: d.id))),
                  trailing: IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => tripVm.removeDestination(trip, day, id),
                  ),
                );
              }),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add destination'),
                onPressed: () => _pickDestination(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog listing every destination to add to this day.
  Future<void> _pickDestination(BuildContext context) async {
    final all = context.read<DestinationViewModel>().all;
    final tripVm = context.read<TripViewModel>();
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text('Add to Day $day'),
        children: [
          SizedBox(
            width: double.maxFinite,
            height: 360,
            child: ListView(
              children: [
                for (final d in all)
                  ListTile(
                    leading: Icon(categoryIcon(d.category)),
                    title: Text(d.name),
                    subtitle: Text(d.district),
                    onTap: () => Navigator.pop(context, d.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked != null) await tripVm.addDestination(trip, day, picked);
  }
}