import 'package:flutter/material.dart';

import '../explore/explore_screen.dart';
import '../profile/profile_screen.dart';
import '../saved/saved_screen.dart';
import '../trips/trips_screen.dart';
import 'home_screen.dart';

const Color _blue = Color(0xFF046CB8);
const Color _lightBlue = Color(0xFF0A84FF);

/// Main scaffold with the 5-tab floating bottom navigation bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's state (scroll position, filters).
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(goToTab: _goTo),
          const ExploreScreen(),
          const TripsScreen(),
          const SavedScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _FloatingNavBar(index: _index, onTap: _goTo),
    );
  }
}

class _NavData {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _NavData(this.icon, this.selectedIcon, this.label);
}

const List<_NavData> _items = [
  _NavData(Icons.home_outlined, Icons.home_rounded, 'Home'),
  _NavData(Icons.explore_outlined, Icons.explore_rounded, 'Explore'),
  _NavData(Icons.luggage_outlined, Icons.luggage_rounded, 'My Trips'),
  _NavData(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
  _NavData(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
];

/// Rounded bar that floats above the bottom edge.
class _FloatingNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _FloatingNavBar({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: cs.outlineVariant.withAlpha(120)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                _NavItem(
                  data: _items[i],
                  selected: i == index,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _NavData data;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Blue gradient pill behind the selected icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: selected ? 56 : 40,
              height: 34,
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(colors: [_lightBlue, _blue])
                    : null,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                selected ? data.selectedIcon : data.icon,
                size: 22,
                color: selected ? Colors.white : cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              data.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}