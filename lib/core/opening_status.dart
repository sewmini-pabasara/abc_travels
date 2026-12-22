import 'package:flutter/material.dart';

import '../models/destination.dart';

/// The four states an "open now" badge can show.
enum OpenState { open, closingSoon, closed, allDay }

/// Result of checking a destination's opening hours against the clock.
class OpenStatus {
  final OpenState state;
  final String label;

  const OpenStatus(this.state, this.label);

  Color get color => switch (state) {
    OpenState.open => const Color(0xFF16A34A), // green
    OpenState.closingSoon => const Color(0xFFF59E0B), // amber
    OpenState.closed => const Color(0xFFDC2626), // red
    OpenState.allDay => const Color(0xFF0A84FF), // blue
  };

  IconData get icon => switch (state) {
    OpenState.open => Icons.door_front_door_rounded,
    OpenState.closingSoon => Icons.timelapse_rounded,
    OpenState.closed => Icons.do_not_disturb_on_rounded,
    OpenState.allDay => Icons.all_inclusive_rounded,
  };
}

/// How many minutes before closing the badge switches to "Closes soon".
const int kClosingSoonMinutes = 60;

/// Current time in Sri Lanka (UTC+05:30).
///
/// Tourists often keep their phone on their home time zone, so the badge
/// uses Sri Lanka time instead of the phone's local time.
DateTime sriLankaNow() =>
    DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

/// Formats minutes since midnight as "7:00 AM".
String formatMinutes(int minutes) {
  final h24 = (minutes ~/ 60) % 24;
  final m = minutes % 60;
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  final suffix = h24 < 12 ? 'AM' : 'PM';
  return '$h12:${m.toString().padLeft(2, '0')} $suffix';
}

/// Works out whether [d] is open at [now] (defaults to Sri Lanka time).
///
/// Returns null when the place has no structured hours (seasonal places,
/// temples without published hours...), so no badge is shown rather than
/// a guess.
OpenStatus? openStatusFor(Destination d, {DateTime? now}) {
  if (d.openAllDay) return const OpenStatus(OpenState.allDay, 'Open 24 hours');

  final open = d.openMin;
  final weekday = d.closeMin;
  if (open == null || weekday == null) return null;

  final t = now ?? sriLankaNow();
  final isWeekend =
      t.weekday == DateTime.saturday || t.weekday == DateTime.sunday;
  final close = isWeekend && d.closeMinWeekend != null
      ? d.closeMinWeekend!
      : weekday;
  final minutes = t.hour * 60 + t.minute;

  if (minutes < open) {
    return OpenStatus(OpenState.closed, 'Closed · opens ${formatMinutes(open)}');
  }
  if (minutes >= close) {
    return OpenStatus(
        OpenState.closed, 'Closed · opens ${formatMinutes(open)} tomorrow');
  }
  if (close - minutes <= kClosingSoonMinutes) {
    return OpenStatus(
        OpenState.closingSoon, 'Closes soon · ${formatMinutes(close)}');
  }
  return OpenStatus(OpenState.open, 'Open now · until ${formatMinutes(close)}');
}

/// Coloured pill that shows the open / closed status of a destination.
///
/// [onPhoto] = true gives a dark see-through style for use on top of photos;
/// false gives a light tinted style for normal pages. Shows nothing when the
/// destination has no structured hours.
class OpenStatusBadge extends StatelessWidget {
  final Destination destination;
  final bool onPhoto;

  const OpenStatusBadge({
    super.key,
    required this.destination,
    this.onPhoto = false,
  });

  @override
  Widget build(BuildContext context) {
    final status = openStatusFor(destination);
    if (status == null) return const SizedBox.shrink();

    final fg = onPhoto ? Colors.white : status.color;
    return Semantics(
      label: status.label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: onPhoto ? const Color(0x80000000) : status.color.withAlpha(30),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Small coloured dot, like a "live" indicator.
            Container(
              width: 8,
              height: 8,
              decoration:
              BoxDecoration(color: status.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}