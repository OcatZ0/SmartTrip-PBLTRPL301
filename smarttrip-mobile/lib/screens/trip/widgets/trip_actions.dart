import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/trip_error_message.dart';
import '../../../core/notifications/local_notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/trip_service.dart';
import '../../saved_trip/trip_tersimpan_screen.dart';

/// Item of the trip menus (itinerary and Trip Tersimpan card). A destructive
/// item is drawn in the error color.
PopupMenuItem<String> tripMenuItem(
  BuildContext context,
  String value,
  IconData icon,
  String label, {
  bool destructive = false,
}) {
  final iconColor = destructive ? Theme.of(context).colorScheme.error : AppColors.sea600;
  final textColor = destructive ? Theme.of(context).colorScheme.error : AppColors.ink;
  return PopupMenuItem(
    value: value,
    child: Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 12),
        Text(label, style: appText(14, FontWeight.w600, textColor)),
      ],
    ),
  );
}

/// F011 Hapus Trip, shared by the itinerary menu and the Trip Tersimpan
/// card: asks first, then deletes (soft delete on the server). Returns true
/// once the trip is gone.
Future<bool> confirmDeleteTrip(
  BuildContext context,
  WidgetRef ref, {
  required int tripsId,
  required String title,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.tripDeleteTitle),
      content: Text(l10n.tripDeleteBody(title)),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.actionCancel)),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(dialogContext).colorScheme.error),
          child: Text(l10n.actionDelete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(tripServiceProvider).deleteTrip(tripsId);
    ref.invalidate(savedTripsProvider);
    ref.read(localNotificationServiceProvider).cancelTripReminders(tripsId).ignore();
    messenger.showSnackBar(SnackBar(content: Text(l10n.tripDeleted(title))));
    return true;
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(tripErrorMessage(error, l10n))));
    return false;
  }
}
