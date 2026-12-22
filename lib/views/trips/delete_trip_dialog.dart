import 'package:flutter/material.dart';

/// Asks the user to confirm deleting a trip.
/// Shared by the trips list (swipe or menu) and the trip detail screen, so
/// the wording and look are the same everywhere. Returns true only when the
/// user taps "Delete"; Cancel, tapping outside or the back button give false.
Future<bool> confirmDeleteTrip(BuildContext context, String title) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.delete_forever_rounded,
          color: Colors.red, size: 36),
      title: const Text('Delete trip?'),
      content: Text(
        '"$title" will be removed together with its itinerary, budget and '
            'expenses. This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok ?? false;
}