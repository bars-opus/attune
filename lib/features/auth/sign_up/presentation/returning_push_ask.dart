import 'package:attune/core/notifications/services/onesignal_service.dart'
    show signUpPushAskNeededProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The account that just signed back in but still owes the gate something
/// (a date of birth, a name): the gate shows the notifications screen once
/// nothing is missing (owner 2026-11-30). Memory only; null otherwise, so an
/// ordinary launch never asks.
final returningPushAskProvider = StateProvider<String?>((ref) => null);

/// Whether notifications are off and the OS can still show its dialog, read
/// afresh: someone who said no for good is never asked again, and anything
/// slow or unknown is a no.
Future<bool> readPushAskNeeded(WidgetRef ref) async {
  try {
    return await ref.refresh(signUpPushAskNeededProvider.future);
  } catch (_) {
    return false;
  }
}
