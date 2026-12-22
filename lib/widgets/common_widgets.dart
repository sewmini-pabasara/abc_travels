import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/opening_status.dart';
import '../core/utils.dart';
import '../models/destination.dart';

/// Destination photo with a blue placeholder (used when no image / offline).
class DestinationImage extends StatelessWidget {
  final String url;
  final String category;
  final double height;

  const DestinationImage({
    super.key,
    required this.url,
    required this.category,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3AA0FF), Color(0xFF046CB8), Color(0xFF0B3C6F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          categoryIcon(category),
          size: 56,
          color: Colors.white.withAlpha(90),
        ),
      ),
    );
    if (url.isEmpty) return placeholder;

    // Bundled image (assets/...): always available, even offline.
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => placeholder,
      errorWidget: (_, __, ___) => placeholder,
    );
  }
}

/// Round white heart button that sits on top of photos.
class FavouriteButton extends StatelessWidget {
  final bool isFavourite;
  final VoidCallback onPressed;

  const FavouriteButton({
    super.key,
    required this.isFavourite,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: isFavourite ? 'Remove from saved' : 'Save',
    child: Material(
      color: const Color(0xE6FFFFFF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            isFavourite ? Icons.favorite : Icons.favorite_border,
            size: 20,
            color: isFavourite ? Colors.red : Colors.black54,
          ),
        ),
      ),
    ),
  );
}

/// Small dark pill with an icon + text, used on top of photos.
class OverlayChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const OverlayChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0x66000000),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// Photo card used in lists and carousels. All text sits on top of the photo.
/// [height] is the full card height.
class DestinationCard extends StatelessWidget {
  final Destination destination;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavourite;
  final double height;
  final EdgeInsetsGeometry margin;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.isFavourite,
    required this.onTap,
    required this.onFavourite,
    this.height = 200,
    this.margin = const EdgeInsets.only(bottom: 14),
  });

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return Container(
      margin: margin,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DestinationImage(
                url: d.imageUrl, category: d.category, height: height),

            // Dark fade at the bottom so the white text is readable
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1.0],
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),

            // Tap area (below the heart button)
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),

            Positioned(
              top: 10,
              left: 10,
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OverlayChip(
                        icon: categoryIcon(d.category), label: d.category),
                    const SizedBox(height: 6),
                    // Live "Open now / Closed" status (hidden if unknown).
                    OpenStatusBadge(destination: d, onPhoto: true),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: FavouriteButton(
                  isFavourite: isFavourite, onPressed: onFavourite),
            ),

            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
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
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 15, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            d.district,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0x33FFFFFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            feeLabel(d.entryFeeLkr),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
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
      ),
    );
  }
}

/// Shown when data is being served from the offline cache.
class OfflineBanner extends StatelessWidget {
  final bool show;
  const OfflineBanner({super.key, required this.show});

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Icon(Icons.cloud_off, size: 18, color: cs.onSecondaryContainer),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Offline mode: showing saved data. Changes sync when you reconnect.',
            style: TextStyle(color: cs.onSecondaryContainer),
          ),
        ),
      ]),
    );
  }
}

/// Friendly empty-state placeholder.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).disabledColor),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}