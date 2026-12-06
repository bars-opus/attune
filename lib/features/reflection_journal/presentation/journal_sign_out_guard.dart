// Before a sign-out wipes this phone (final review I3, owner ruling): the
// journal's unsent writing is sent first if it can be (at most 5 s); if any
// is still on the phone the person is asked, "Keep me signed in" being the
// default. Quick exit never asks (safety): it wipes at once.
import 'dart:async';

import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/journal_sync.dart';

/// How long sign-out waits for unsent writing to go.
const journalSignOutSendWait = Duration(seconds: 5);

/// True when signing out may go ahead.
Future<bool> journalReadyToSignOut(
  BuildContext context,
  T Function<T>(ProviderListenable<T>) read,
) async {
  JournalSync? sync;
  try {
    sync = read(journalSyncProvider);
    await sync?.start().timeout(const Duration(seconds: 2));
  } catch (_) {
    return true; // no outbox to speak of
  }
  if (sync == null || !sync.hasUnsaved) return true;
  try {
    await sync.drain(quick: true).timeout(journalSignOutSendWait);
  } catch (_) {} // still unsent: asked below
  if (!sync.hasUnsaved) return true;
  if (!context.mounted) return false;
  return ConfirmationDialog.show(
    context: context,
    type: ConfirmationType.warning,
    title: 'Journal writing not saved',
    message: "Some journal writing isn't saved yet. If you sign out now it will be deleted from this phone.",
    confirmText: 'Sign out anyway',
    cancelText: 'Keep me signed in',
  );
}
