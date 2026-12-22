import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../viewmodels/destination_view_model.dart';
import '../../viewmodels/favourite_view_model.dart';
import '../../widgets/common_widgets.dart';
import '../map/map_screen.dart';
import 'destination_detail_screen.dart';

/// Browse + search + filter (free entry, category, district, entry-fee budget).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DestinationViewModel>();
    final fav = context.watch<FavouriteViewModel>();
    final results = vm.filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Map view',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MapScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: vm.setQuery,
              decoration: const InputDecoration(
                hintText: 'Search by name, place or keyword',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                // Free entry toggle: combines with the category chips.
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(Icons.money_off_rounded,
                        size: 18,
                        color: vm.freeOnly
                            ? Colors.white
                            : const Color(0xFF16A34A)),
                    label: Text('Free entry (${vm.freeCount})'),
                    selected: vm.freeOnly,
                    showCheckmark: false,
                    selectedColor: const Color(0xFF16A34A),
                    labelStyle: TextStyle(
                      color: vm.freeOnly ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: vm.setFreeOnly,
                  ),
                ),
                _chip('All', vm.category == null, () => vm.setCategory(null)),
                for (final c in vm.categories)
                  _chip(c, vm.category == c, () => vm.setCategory(c)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String?>(
              // The key changes with the selected district, so "Reset"
              // (which sets it back to null) also resets this field.
              key: ValueKey(vm.district),
              initialValue: vm.district,
              decoration: const InputDecoration(
                labelText: 'Location (district)',
                prefixIcon: Icon(Icons.location_on_outlined),
                contentPadding:
                EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem<String?>(
                    value: null, child: Text('All districts')),
                for (final d in vm.districts)
                  DropdownMenuItem<String?>(value: d, child: Text(d)),
              ],
              onChanged: vm.setDistrict,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(children: [
              const Icon(Icons.payments_outlined),
              const SizedBox(width: 8),
              Text(vm.maxFee >= kFeeSliderMax
                  ? 'Entry fee: any'
                  : 'Entry fee up to ${formatLkr(vm.maxFee)}'),
              const Spacer(),
              TextButton(
                  onPressed: vm.clearFilters, child: const Text('Reset')),
            ]),
          ),
          Slider(
            value: vm.maxFee,
            min: 0,
            max: kFeeSliderMax,
            divisions: 12,
            label: vm.maxFee >= kFeeSliderMax ? 'Any' : formatLkr(vm.maxFee),
            onChanged: vm.setMaxFee,
          ),
          Expanded(
            child: vm.loading
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                ? const EmptyState(
              icon: Icons.search_off,
              title: 'No destinations found',
              message: 'Try a different search or reset the filters.',
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: results.length,
              itemBuilder: (_, i) {
                final d = results[i];
                return DestinationCard(
                  destination: d,
                  isFavourite: fav.isFav(d.id),
                  onFavourite: () => fav.toggle(d.id),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          DestinationDetailScreen(destinationId: d.id),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}