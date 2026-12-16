import 'package:attune/features/auth/providers/auth_provider.dart'
    show currentUserProvider;
import 'package:attune/features/location/data/location_safety_note_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone's memory of the location safety notes (tests use a fake).
final locationSafetyNoteStoreProvider = Provider<LocationSafetyNoteStore>(
  (ref) => const PrefsLocationSafetyNoteStore(),
);

/// Whose notes these are: the signed-in person's id. Without one (never in
/// a chat) the notes are kept under a shared key and still shown.
final locationNoteUserKeyProvider = Provider<String>((ref) {
  try {
    return ref.watch(currentUserProvider)?.id ?? 'signed-out';
  } catch (_) {
    return 'signed-out';
  }
});
