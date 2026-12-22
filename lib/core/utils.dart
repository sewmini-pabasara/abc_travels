import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// Upper end of the budget filter slider. At the max, the filter is "Any".
const double kFeeSliderMax = 12000;

const List<String> kExpenseCategories = [
  'Food',
  'Transport',
  'Hotel',
  'Activities',
  'Other',
];

/// Firestore writes only complete once the server acknowledges them. When the
/// device is offline the write is still stored in the local cache and synced
/// automatically later, so we stop waiting after a short time and let the UI
/// continue instead of freezing.
Future<void> queued(Future<void> write) =>
    write.timeout(const Duration(seconds: 2), onTimeout: () {});

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Opens a link or phone dialer, reporting a friendly error on failure.
Future<void> openUri(BuildContext context, Uri uri) async {
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) showSnack(context, 'Could not open this link');
}

String formatLkr(double v) => 'LKR ${NumberFormat('#,##0').format(v)}';
String feeLabel(double v) => v <= 0 ? 'Free' : formatLkr(v);
String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

IconData categoryIcon(String category) {
  switch (category) {
    case 'Heritage':
      return Icons.account_balance;
    case 'Nature':
      return Icons.park;
    case 'Beach':
      return Icons.beach_access;
    case 'Wildlife':
      return Icons.pets;
    case 'Adventure':
      return Icons.hiking;
    case 'Culture':
      return Icons.temple_buddhist;
    case 'City':
      return Icons.location_city;
    default:
      return Icons.place;
  }
}

IconData expenseIcon(String category) {
  switch (category) {
    case 'Food':
      return Icons.restaurant;
    case 'Transport':
      return Icons.directions_bus;
    case 'Hotel':
      return Icons.hotel;
    case 'Activities':
      return Icons.local_activity;
    default:
      return Icons.receipt_long;
  }
}