import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/destination.dart';
import '../../viewmodels/destination_view_model.dart';
import '../explore/destination_detail_screen.dart';

/// Map of all destinations (OpenStreetMap tiles, no API key needed).
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final destinations = context.watch<DestinationViewModel>().all;

    return Scaffold(
      appBar: AppBar(title: const Text('Destinations map')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(7.8731, 80.7718), // centre of Sri Lanka
          initialZoom: 7,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.abctravels.abc_travels',
          ),
          MarkerLayer(
            markers: [
              for (final d in destinations)
                Marker(
                  point: LatLng(d.lat, d.lng),
                  width: 44,
                  height: 44,
                  child: GestureDetector(
                    onTap: () => _showPreview(context, d),
                    child: const Icon(Icons.location_on,
                        color: Colors.red, size: 40),
                  ),
                ),
            ],
          ),
          const SimpleAttributionWidget(
            source: Text('OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }

  void _showPreview(BuildContext context, Destination d) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(d.name, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${d.district} | ${d.category} | ${feeLabel(d.entryFeeLkr)}'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) =>
                            DestinationDetailScreen(destinationId: d.id)));
                  },
                  child: const Text('View details'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => openUri(
                    context,
                    Uri.parse(
                        'https://www.google.com/maps/dir/?api=1&destination=${d.lat},${d.lng}'),
                  ),
                  child: const Text('Directions'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
