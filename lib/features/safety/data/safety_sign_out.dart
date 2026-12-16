import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/couple_map/data/couple_map_device_data.dart';
import 'package:attune/features/location/live_location_device_wipes.dart'
    show liveLocationStopBeforeSignOutProvider;
import 'package:attune/features/stories/data/story_device_wipe.dart';
import 'package:attune/features/stories/data/story_outbox_wipe.dart';
import 'package:attune/features/together/data/together_device_surfaces.dart';
import 'package:attune/features/together/presentation/together_providers.dart'
    show
        togetherWidgetEnabledProvider,
        togetherLiveEnabledProvider,
        togetherMirrorEnabledProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Sign out to the login screen with no BuildContext (Spec 2: the lock gate
/// sits above the Navigator). The same sequence as LogoutAction, without its
/// confirmation sheet. The caller checks it worked before opening anything
/// (review I1).
Future<void> safetySignOut(Ref ref) async {
  var refused = false;
  try {
    await ref.read(authOperationsProvider).signOut();
  } catch (_) {
    // AuthOperations refuses while busy; the SDK's own sign-out below always
    // clears the local session first.
    refused = true;
  }
  if (ref.read(currentUserProvider) != null) {
    // Chat review #18: this fallback skips AuthOperations, so release the
    // device here too (bounded by its owner; a repeat is a no-op).
    // Send location fix pass (final review I-3): end any live share while
    // the session can still prove whose it is (the registry below runs only
    // after the sign-out). Side by side with the release, and bounded, so
    // sign-out is never held long; what misses the server is owed.
    Future<void> stopLiveLocation() async {
      try {
        await ref
            .read(liveLocationStopBeforeSignOutProvider)()
            .timeout(const Duration(seconds: 2));
      } catch (_) {}
    }

    Future<void> release() async {
      try {
        await ref.read(signOutHooksProvider).beforeSignOut?.call();
      } catch (_) {}
    }

    await Future.wait([stopLiveLocation(), release()]);
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}
  }
  try {
    // The AuthOperations path above may have been refused (busy); wipe the
    // story outbox here too. A repeat is a no-op. Bounded by its owner.
    await ref.read(storyOutboxWiperProvider).wipeAll();
  } catch (_) {}
  // Spec 1 §5.8: the device wipes too, for the same reason (a repeat is a
  // no-op). Bounded at 3 s by the registry; its own try, like each step.
  try {
    await ref.read(deviceWipeRegistryProvider).run(WipeMoment.signOut);
  } catch (_) {}
  if (refused) {
    try {
      // Nor did its image wipe run: story thumbnails and chat photos, on
      // disk and decoded, go here (stories batch-4 review #5). Bounded.
      await clearStoryDeviceState(ref).timeout(const Duration(seconds: 3));
    } catch (_) {}
  }
  try {
    await clearTogetherDeviceSurfaces();
    // The map's home area, pin choice, tile cache and pin faces too, so
    // the next account on this phone inherits none of them.
    await clearCoupleMapDeviceData().catchError((Object _) {});
    await ref.read(preferencesServiceProvider).clearUserData();
  } catch (_) {}
  ref.invalidate(togetherWidgetEnabledProvider);
  ref.invalidate(togetherLiveEnabledProvider);
  ref.invalidate(togetherMirrorEnabledProvider);
  ref.read(routingNotifierProvider).clearUser();
  ref.read(appRouterProvider).go(RouteNames.intro);
}
