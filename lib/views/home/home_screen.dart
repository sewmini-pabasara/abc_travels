import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/opening_status.dart';
import '../../core/utils.dart';
import '../../models/destination.dart';
import '../../services/auth_service.dart';
import '../../viewmodels/destination_view_model.dart';
import '../../viewmodels/favourite_view_model.dart';
import '../../viewmodels/theme_view_model.dart';
import '../../viewmodels/trip_view_model.dart';
import '../../widgets/common_widgets.dart';
import '../chatbot/chatbot_screen.dart';
import '../emergency/emergency_screen.dart';
import '../explore/destination_detail_screen.dart';
import '../map/map_screen.dart';
import '../trips/trip_detail_screen.dart';

const Color _blue = Color(0xFF046CB8);
const Color _lightBlue = Color(0xFF0A84FF);

class HomeScreen extends StatefulWidget {
  final void Function(int tabIndex) goToTab;
  const HomeScreen({super.key, required this.goToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  final _hero = PageController(viewportFraction: 0.92);
  String _query = '';
  String? _category; // null = All
  bool _freeOnly = false; // "Free entry" chip
  int _heroPage = 0;

  @override
  void dispose() {
    _search.dispose();
    _hero.dispose();
    super.dispose();
  }

  bool get _searching =>
      _query.trim().isNotEmpty || _category != null || _freeOnly;

  void _clearSearch() {
    _search.clear();
    setState(() {
      _query = '';
      _category = null;
      _freeOnly = false;
    });
  }

  void _openDetail(Destination d) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailScreen(destinationId: d.id),
      ),
    );
  }

  /// Live search: matches name, district, category and description.
  List<Destination> _results(List<Destination> all) {
    final q = _query.trim().toLowerCase();
    return all.where((d) {
      final matchesText = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.district.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q);
      final matchesCategory = _category == null || d.category == _category;
      final matchesFree = !_freeOnly || d.isFree;
      return matchesText && matchesCategory && matchesFree;
    }).toList();
  }

  Widget _categoryChip(String label, String? value, IconData icon) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 18, color: selected ? Colors.white : _lightBlue),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: _blue,
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }

  /// "Free entry" toggle chip (works together with the category chips).
  Widget _freeChip(int count) {
    const green = Color(0xFF16A34A);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        avatar: Icon(Icons.money_off_rounded,
            size: 18, color: _freeOnly ? Colors.white : green),
        label: Text('Free entry ($count)'),
        selected: _freeOnly,
        showCheckmark: false,
        selectedColor: green,
        labelStyle: TextStyle(
          color: _freeOnly ? Colors.white : null,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
        onSelected: (v) => setState(() => _freeOnly = v),
      ),
    );
  }

  // ---------------------------------------------------------------- search
  List<Widget> _resultsSection(
      DestinationViewModel dest,
      FavouriteViewModel fav,
      ) {
    final results = _results(dest.all);
    return [
      Row(
        children: [
          Text(
            '${results.length} ${results.length == 1 ? 'place' : 'places'} found',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          TextButton(onPressed: _clearSearch, child: const Text('Clear')),
        ],
      ),
      const SizedBox(height: 8),
      if (results.isEmpty)
        const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No places found',
          message: 'Try a different name, district or category.',
        )
      else
        ...results.map(
              (d) => DestinationCard(
            destination: d,
            isFavourite: fav.isFav(d.id),
            onFavourite: () => fav.toggle(d.id),
            onTap: () => _openDetail(d),
          ),
        ),
    ];
  }

  // ------------------------------------------------------------- main page
  List<Widget> _homeSections(
      DestinationViewModel dest,
      FavouriteViewModel fav,
      TripViewModel trips,
      ) {
    final cs = Theme.of(context).colorScheme;
    final featured = dest.popular.take(3).toList();
    final popular =
    dest.all.length > 3 ? dest.all.skip(3).take(8).toList() : dest.popular;

    return [
      // Featured carousel
      if (dest.loading)
        const SizedBox(
          height: 230,
          child: Center(child: CircularProgressIndicator()),
        )
      else ...[
        SizedBox(
          height: 230,
          child: PageView.builder(
            controller: _hero,
            itemCount: featured.length,
            onPageChanged: (i) => setState(() => _heroPage = i),
            itemBuilder: (_, i) {
              final d = featured[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _HeroCard(
                  destination: d,
                  isFavourite: fav.isFav(d.id),
                  onFavourite: () => fav.toggle(d.id),
                  onTap: () => _openDetail(d),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            featured.length,
                (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _heroPage ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == _heroPage ? _blue : cs.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
      const SizedBox(height: 18),

      // Quick actions
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // All three use the same "rounded" icon style so they match.
          _QuickAction(
            icon: Icons.location_on_rounded, // map pin
            label: 'Map',
            color: _lightBlue,
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MapScreen())),
          ),
          _QuickAction(
            icon: Icons.account_balance_wallet_rounded, // wallet
            label: 'Budget',
            color: const Color(0xFFF59E0B),
            onTap: () => widget.goToTab(2),
          ),
          _QuickAction(
            icon: Icons.emergency_rounded, // medical emergency symbol
            label: 'Emergency',
            color: const Color(0xFFEF4444),
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EmergencyScreen())),
          ),
        ],
      ),
      const SizedBox(height: 20),

      // Popular places
      _SectionHeader(title: 'Popular places', onSeeAll: () => widget.goToTab(1)),
      const SizedBox(height: 8),
      SizedBox(
        height: 268,
        child: dest.loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: popular.length,
          itemBuilder: (_, i) {
            final d = popular[i];
            return SizedBox(
              width: 210,
              child: DestinationCard(
                height: 250,
                margin: const EdgeInsets.only(right: 12, bottom: 18),
                destination: d,
                isFavourite: fav.isFav(d.id),
                onFavourite: () => fav.toggle(d.id),
                onTap: () => _openDetail(d),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),

      // Upcoming trips
      _SectionHeader(title: 'Upcoming trips', onSeeAll: () => widget.goToTab(2)),
      const SizedBox(height: 8),
      if (trips.upcoming.isEmpty)
        _EmptyTripsCard(onTap: () => widget.goToTab(2))
      else
        ...trips.upcoming.take(3).map(
              (t) => _TripCard(
            title: t.title,
            dates: '${formatDate(t.startDate)} - ${formatDate(t.endDate)}',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => TripDetailScreen(tripId: t.id)),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final dest = context.watch<DestinationViewModel>();
    final fav = context.watch<FavouriteViewModel>();
    final trips = context.watch<TripViewModel>();
    final themeVm = context.watch<ThemeViewModel>();
    final user = context.read<AuthService>().currentUser;
    final first = (user?.displayName ?? 'Traveller').split(' ').first;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            // Logo tile
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/logo.png',
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.travel_explore, color: _blue),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'ABC Travels',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: themeVm.isDark ? 'Light mode' : 'Dark mode',
            icon: Icon(
              themeVm.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: themeVm.toggle,
          ),
          IconButton(
            tooltip: 'Help',
            icon: const Icon(Icons.support_agent_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChatbotScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          OfflineBanner(show: dest.fromCache),
          Text(
            'Hello!! $first!',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Where to next in Sri Lanka?',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),

          // Live search bar
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search places, districts...',
              prefixIcon: const Icon(Icons.search_rounded, color: _lightBlue),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: _clearSearch,
              ),
              filled: true,
              fillColor: cs.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: _blue, width: 1.8),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Category filter chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _categoryChip('All', null, Icons.apps_rounded),
                _freeChip(dest.freeCount),
                ...dest.categories
                    .map((c) => _categoryChip(c, c, categoryIcon(c))),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_searching)
            ..._resultsSection(dest, fav)
          else
            ..._homeSections(dest, fav, trips),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- widgets

/// Big featured photo with the name on top (like the reference design).
class _HeroCard extends StatelessWidget {
  final Destination destination;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavourite;

  const _HeroCard({
    required this.destination,
    required this.isFavourite,
    required this.onTap,
    required this.onFavourite,
  });

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DestinationImage(url: d.imageUrl, category: d.category, height: 230),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.35, 1.0],
                colors: [Colors.transparent, Color(0xD9000000)],
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OverlayChip(
                      icon: categoryIcon(d.category), label: d.category),
                  const SizedBox(height: 6),
                  OpenStatusBadge(destination: d, onPhoto: true),
                ],
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: FavouriteButton(
                isFavourite: isFavourite, onPressed: onFavourite),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    d.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 16, color: Colors.white70),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          d.district,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      const Spacer(),
      if (onSeeAll != null)
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
    ],
  );
}

/// Square quick-action tile: coloured gradient box with a white icon,
/// a soft shadow in the same colour, and a label underneath.
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                // Lighter shade at the top-left, full colour at the bottom-right.
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(color, Colors.white, 0.25)!, color],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: color.withAlpha(90),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Blue gradient card for an upcoming trip.
class _TripCard extends StatelessWidget {
  final String title;
  final String dates;
  final VoidCallback onTap;
  const _TripCard({
    required this.title,
    required this.dates,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [_lightBlue, _blue]),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0x33FFFFFF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child:
                  const Icon(Icons.luggage_rounded, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dates,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _EmptyTripsCard extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyTripsCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withAlpha(36),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.add_road, color: Color(0xFFF59E0B)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No upcoming trips',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Plan your first trip',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _lightBlue),
          ],
        ),
      ),
    );
  }
}