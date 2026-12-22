import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/opening_status.dart';
import '../../core/seed_data.dart';
import '../../core/utils.dart';
import '../../models/destination.dart';
import '../../viewmodels/destination_view_model.dart';
import '../../viewmodels/favourite_view_model.dart';
import '../../viewmodels/trip_view_model.dart';
import '../../widgets/common_widgets.dart';
import '../trips/trip_form_screen.dart';

class DestinationDetailScreen extends StatelessWidget {
  final String destinationId;
  const DestinationDetailScreen({super.key, required this.destinationId});

  @override
  Widget build(BuildContext context) {
    final d = context.watch<DestinationViewModel>().byId(destinationId);
    final fav = context.watch<FavouriteViewModel>();

    if (d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'Destination not found',
          message: 'It may have been removed.',
        ),
      );
    }

    final text = Theme.of(context).textTheme;
    final point = LatLng(d.lat, d.lng);

    return Scaffold(
      appBar: AppBar(
        title: Text(d.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Save',
            onPressed: () => fav.toggle(d.id),
            icon: Icon(
              fav.isFav(d.id) ? Icons.favorite : Icons.favorite_border,
              color: fav.isFav(d.id) ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          DestinationImage(url: d.imageUrl, category: d.category, height: 220),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.name,
                    style:
                    text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  Chip(
                      avatar: Icon(categoryIcon(d.category), size: 18),
                      label: Text(d.category)),
                  Chip(
                      avatar: const Icon(Icons.location_on, size: 18),
                      label: Text(d.district)),
                ]),
                const SizedBox(height: 12),
                Text(d.description, style: text.bodyLarge),
                const Divider(height: 32),
                _InfoRow(Icons.payments_outlined, 'Entry fee',
                    feeLabel(d.entryFeeLkr)),
                _InfoRow(Icons.schedule, 'Opening hours', d.openingHours),
                Padding(
                  padding: const EdgeInsets.only(left: 32, top: 2, bottom: 4),
                  child: OpenStatusBadge(destination: d),
                ),
                _HoursSourceNote(destination: d),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 180,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: point,
                        initialZoom: 11,
                        interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.abctravels.abc_travels',
                        ),
                        MarkerLayer(markers: [
                          Marker(
                            point: point,
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.location_on,
                                color: Colors.red, size: 40),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.directions),
                  label: const Text('Open directions'),
                  onPressed: () => openUri(
                    context,
                    Uri.parse(
                        'https://www.google.com/maps/dir/?api=1&destination=${d.lat},${d.lng}'),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add to a trip'),
                  onPressed: () => _showAddToTrip(context, d),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddToTrip(BuildContext context, Destination d) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddToTripSheet(destination: d),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 20),
      const SizedBox(width: 12),
      Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
      Expanded(child: Text(value)),
    ]),
  );
}

/// Bottom sheet to pick a trip and a day for this destination.
class _AddToTripSheet extends StatefulWidget {
  final Destination destination;
  const _AddToTripSheet({required this.destination});

  @override
  State<_AddToTripSheet> createState() => _AddToTripSheetState();
}

class _AddToTripSheetState extends State<_AddToTripSheet> {
  String? _tripId;
  int _day = 1;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripViewModel>();
    final trips = vm.trips;
    final selected = _tripId == null ? null : vm.byId(_tripId!);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: trips.isEmpty
          ? Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('You have no trips yet.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const TripFormScreen()));
            },
            child: const Text('Create a trip'),
          ),
        ],
      )
          : Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add "${widget.destination.name}" to...',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _tripId,
            decoration: const InputDecoration(labelText: 'Trip'),
            items: [
              for (final t in trips)
                DropdownMenuItem(value: t.id, child: Text(t.title)),
            ],
            onChanged: (v) => setState(() {
              _tripId = v;
              _day = 1;
            }),
          ),
          const SizedBox(height: 12),
          if (selected != null)
            DropdownButtonFormField<int>(
              // New key per trip, so the day field resets to Day 1
              // when a different trip is chosen.
              key: ValueKey('day-$_tripId'),
              initialValue: _day.clamp(1, selected.days),
              decoration: const InputDecoration(labelText: 'Day'),
              items: [
                for (int i = 1; i <= selected.days; i++)
                  DropdownMenuItem(value: i, child: Text('Day $i')),
              ],
              onChanged: (v) => setState(() => _day = v ?? 1),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: selected == null
                  ? null
                  : () async {
                await vm.addDestination(
                    selected, _day, widget.destination.id);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                showSnack(context,
                    'Added to ${selected.title} (Day $_day)');
              },
              child: const Text('Add'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small note under the opening hours that says where they come from.
///
/// * Official hours: green "verified" badge + the official source + the date
///   they were checked, so the tourist knows the times can be trusted.
/// * No official hours: an amber note saying so, instead of made-up times.
class _HoursSourceNote extends StatelessWidget {
  final Destination destination;
  const _HoursSourceNote({required this.destination});

  @override
  Widget build(BuildContext context) {
    final official = destination.hasOfficialHours;
    final color = official ? const Color(0xFF16A34A) : const Color(0xFFD97706);
    final text = official
        ? 'Official hours - ${destination.hoursSource}. '
        'Checked ${SeedData.hoursCheckedOn}.'
        : 'No official opening hours are published for this place. '
        'Times may change - check locally before you go.';

    return Container(
      margin: const EdgeInsets.only(left: 32, top: 2, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(official ? Icons.verified_rounded : Icons.info_outline_rounded,
              size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                )),
          ),
        ],
      ),
    );
  }
}