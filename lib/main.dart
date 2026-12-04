import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:attune/core/device/app_icon.dart';
import 'package:attune/app/app.dart';
import 'package:attune/app/device_wipes.dart';
import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/routing/sign_in_boot.dart';
import 'package:attune/core/config/env.dart';
import 'package:attune/core/notifications/config/feature/notification_config.dart';
import 'package:attune/core/notifications/config/notification_config.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/platform/install_referrer.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/auth/providers/auth_provider.dart'
    show SignOutHooks, signOutHooksProvider;
import 'package:attune/features/chat/data/cache/chat_cache_service.dart';
import 'package:attune/features/couple_map/widget/presentation/widget_deep_link.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart'
    show coupleMapEnabledProvider;
import 'package:attune/features/planning/presentation/planning_providers.dart'
    as planning
    show currentRelationshipIdProvider;
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart'
    show PlanningHomeTab;
import 'package:attune/features/auth/sign_up/data/age_gate_store.dart';
import 'package:attune/features/onboarding/data/onboarding_store.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart'
    show homeStateProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:attune/features/safety/data/safety_pin_store.dart';
import 'package:attune/features/safety/domain/services/quick_exit_service.dart';
import 'package:attune/features/safety/presentation/safety_lock_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:attune/app/boot_timeline.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A hot restart (or a crash relaunch) can leave the native keyboard up
  // with no field behind it; start with it down (owner 2026-11-28).
  // A channel error here must not become a start-up error (review M4).
  unawaited(
    SystemChannels.textInput
        .invokeMethod<void>('TextInput.hide')
        .catchError((Object _) {}),
  );
  // Spec 1 W10b (§3.14): how long each step before the first frame takes.
  bootTimeline.start();

  // The couple map (spec 2026-10-16 §6.3). Token from the environment,
  // restricted to the app's bundle IDs in the Mapbox console.
  if (Environment.mapboxAccessToken.isNotEmpty) {
    MapboxOptions.setAccessToken(Environment.mapboxAccessToken);
  }

  await _initializeSupabase();
  bootTimeline.mark('supabase');
  _initializeDeepLinks();
  // Which icon the phone shows, for the splash cover's first frame.
  unawaited(const PlatformAppIcon().current());
  // Spec 1 §5.8: every feature's sign-out and quick-exit wipes, once.
  registerDeviceWipes();
  // Spec 1 W4b (§3.8 RI): an invite code in the Play Install Referrer, read
  // once per install, waits like a link opened while signed out. A session
  // means an update, not a fresh install: nothing is stored (review I-1);
  // with no backend to ask, it waits for the next launch.
  final signedIn = _hasSession();
  if (signedIn != null) {
    unawaited(
      SharedPreferences.getInstance().then(
        (prefs) => readInstallReferrerInvite(prefs, signedIn: signedIn),
      ),
    );
  }
  final chatCache = ChatCacheService();
  // init() recovers from a corrupt or locked store itself and bounds the
  // keystore read; this outer bound is the last line: a cache can never
  // hold the first frame (Spec 16). If it fires, init() keeps running in
  // the background; until it finishes, cache reads miss.
  try {
    await chatCache.init().timeout(const Duration(seconds: 8));
  } catch (error) {
    debugPrint('[startup] chat cache unavailable: ${error.runtimeType}');
  }
  bootTimeline.mark('chat cache');

  final prefs = await SharedPreferences.getInstance();
  bootTimeline.mark('prefs');
  // Spec 1 W2a (§3.6): an under-18 block the iOS Keychain kept across a
  // reinstall is copied back before the router reads it. Bounded: the
  // keystore must never hold the first frame.
  try {
    await AgeGateStore.restoreBlock(prefs).timeout(const Duration(seconds: 1));
  } catch (error) {
    debugPrint('[startup] age block restore skipped: ${error.runtimeType}');
  }
  bootTimeline.mark('age block');
  // Spec 1 §5.3: first launch, the flag (last public config read, else the
  // build default), the guest gate and the under-18 block.
  final routingNotifier = bootRoutingNotifier(prefs);
  final appRouter = createAppRouter(routingNotifier);
  final safetyLockSeed = await _safetyLockSeed();
  bootTimeline.mark('lock seed');

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        routingNotifierProvider.overrideWith((ref) => routingNotifier),
        appRouterProvider.overrideWithValue(appRouter),
        safetyLockSeedProvider.overrideWithValue(safetyLockSeed),
        chatCacheServiceProvider.overrideWithValue(chatCache),
        notificationConfigProvider.overrideWithValue(
          buildNanoEmbryoNotificationConfig(),
        ),
        // Chat review #18: every sign-out releases this phone's push
        // subscription (the auth layer never imports the push plugin).
        signOutHooksProvider.overrideWith(
          (ref) => SignOutHooks(
            beforeSignOut: () =>
                ref.read(oneSignalServiceProvider).beforeSignOut(),
            signOutFailed: () =>
                ref.read(oneSignalServiceProvider).cancelRelease(),
          ),
        ),
      ],
      child: const App(),
    ),
  );
  unawaited(bootTimeline.reportFirstFrame());
}

/// The lock decision before the first frame (Spec 2, review I5): the common
/// unlocked path mounts the Router at once; a locked phone never shows a
/// frame of the app. Null (decide asynchronously) if the keystore can't be
/// read.
/// A hung keystore (seen on some Samsung phones) must not hold the splash:
/// after 3 s the gate decides asynchronously, still fail-closed (review M-1).
Future<SafetyLockState?> _safetyLockSeed() async {
  try {
    return await computeLockSeed(
      quickExitFlag: QuickExitService.requiresSafetyUnlock,
      clearQuickExitFlag: QuickExitService.clearSafetyUnlockRequired,
      pins: SafetyPinStore.instance,
      signedIn: Supabase.instance.client.auth.currentUser != null,
    ).timeout(const Duration(seconds: 3));
  } catch (_) {
    return null;
  }
}

Future<void> _initializeSupabase() async {
  final hasSupabaseConfig =
      Environment.supabaseUrl.isNotEmpty &&
      Environment.supabaseAnonKey.isNotEmpty;

  if (!hasSupabaseConfig) {
    debugPrint('[startup] Supabase config missing; auth/backend disabled.');
    return;
  }

  try {
    await Supabase.initialize(
      url: Environment.supabaseUrl,
      publishableKey: Environment.supabaseAnonKey,
      debug: Environment.isDebug,
    ).timeout(const Duration(seconds: 30));
    debugPrint('[startup] Supabase initialized.');
  } catch (error) {
    debugPrint(
      '[startup] Supabase initialization failed: ${error.runtimeType}',
    );
  }
}

/// Whether a session was restored at boot; null when Supabase isn't up.
bool? _hasSession() {
  try {
    return Supabase.instance.client.auth.currentSession != null;
  } catch (_) {
    return null;
  }
}

void _initializeDeepLinks() {
  final appLinks = AppLinks();

  unawaited(
    appLinks
        .getInitialLink()
        .then((uri) {
          if (uri != null) _handleDeepLink(uri);
        })
        .catchError((error) {
          debugPrint('[deep-link] initial link failed: ${error.runtimeType}');
        }),
  );

  appLinks.uriLinkStream.listen(
    _handleDeepLink,
    onError: (Object error) {
      debugPrint('[deep-link] stream error: ${error.runtimeType}');
    },
  );
}

void _handleDeepLink(Uri uri) {
  debugPrint('[deep-link] received ${_redactUri(uri)}');

  // Entry gates fix 6 (2026-11-27): no `attune://auth/callback` session
  // handler. Sign-in is phone OTP in the app only; a link can never open a
  // session (email, magic-link and OAuth sign-in are gone).

  final planningTab = planningTabFromLink(uri);
  if (planningTab != null) {
    debugPrint('[deep-link] planning link detected.');
    unawaited(_openPlanningWhenReady(planningTab));
    return;
  }

  final inviteCode = _extractInviteCode(uri);
  if (inviteCode != null) {
    debugPrint('[deep-link] invite detected.');
    unawaited(_storePendingInviteCode(inviteCode));
  }
}

Future<void> _storePendingInviteCode(String code) async {
  final prefs = await SharedPreferences.getInstance();
  // Spec 1 §5.5 (W1c): signed out, the code waits in the anonymous slot and
  // the next sign-in claims it within 24 h; signed in, it goes straight to
  // this account's slot.
  String? userId;
  try {
    userId = Supabase.instance.client.auth.currentUser?.id;
  } catch (_) {
    userId = null;
  }
  await OnboardingStore.storeInviteFromLink(prefs, code, userId: userId);

  // Storing the code alone was previously the entire handler — nothing
  // ever navigated, so scanning the invite QR only did something useful if
  // the user happened to wander into onboarding on their own later. Drive
  // there directly: RI-1 for a signed-out visitor, /onboarding (whose gate
  // reads pendingInviteCode back out of the same store only after consent,
  // the date of birth and the name) for anyone signed in.
  //
  // A single addPostFrameCallback only guarantees one frame has been
  // painted — it does NOT guarantee GoRouter's own boot sequence
  // (initialLocation '/_invisible' -> its redirect callback resolving to
  // /intro or /home -> that route's own builder mounting) has fully
  // settled, especially on a cold start where this whole handler is racing
  // that sequence from the very first microtask after runApp. Calling
  // .go() into the middle of that produced a transient "Page not found"
  // GoException that then self-corrected once the boot redirect finished
  // and this retry fired again — waitForRouterSettled below closes that
  // window by polling until the router is actually parked on a real route
  // before this ever calls .go() itself.
  unawaited(_navigateToOnboardingWhenReady());
}

Future<void> _navigateToOnboardingWhenReady() async {
  final context = await waitForRouterSettled();
  if (context == null || !context.mounted) return;

  // A brand-new installer (the most common way to receive an invite —
  // App Store -> first launch) still has isFirstLaunch=true at this
  // point. createAppRouter's redirect unconditionally sends every route
  // except /intro back to /intro while that flag is set, which would
  // silently swallow the .go(onboarding) below and strand the invite —
  // see app_router.dart's redirect callback. Clear it first, the same
  // way IntroScreen's own "Get Started" button does: persist via
  // PreferencesService, then flip RoutingNotifier synchronously so the
  // very next redirect check already sees isFirstLaunch=false.
  // Spec 1 W2a (§5.2, R3): sign_in_boot.dart clears first launch as above,
  // then opens RI-1 for a signed-out invitee and /onboarding for anyone
  // signed in (entry gates fix 4: whatever flow_signin_v2 says).
  await openInviteLanding(context);
}

/// The distance widget's tap (widget spec §6.5): Planning → Map, once the
/// router has settled, for a signed-in, paired person only.
Future<void> _openPlanningWhenReady(PlanningHomeTab tab) async {
  try {
    final context = await waitForRouterSettled();
    if (context == null || !context.mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    await openPlanningFromLink(
      GoRouter.of(context),
      tab,
      signedIn: () => Supabase.instance.client.auth.currentUser != null,
      // Fresh, not cached: after a sign-out the cached id is the last account's.
      relationshipId:
          () => container.refresh(planning.currentRelationshipIdProvider.future),
      mapEnabled: () => container.read(coupleMapEnabledProvider.future),
      // Entry gates fix 5: the router's gate check, on a fresh read of the
      // home state (the cache when offline): nothing owed, no hold.
      accountReady: () async {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) return false;
        await container.read(homeStateProvider(userId).notifier).refresh();
        return container.read(homeStateProvider(userId)).isComplete;
      },
    );
  } catch (error) {
    // Quiet: a link must never crash the app.
    debugPrint('[deep-link] planning link failed: ${error.runtimeType}');
  }
}

const _inviteLinkHost = 'invite.attune.barsopus.com';

String? _extractInviteCode(Uri uri) {
  // Legacy/companion form: attune://invite?code=<code>. Still handled since
  // anything already holding this raw scheme link (e.g. a prior share) must
  // keep working; new links minted by RelationshipInvite.deepLink use the
  // https path form below instead — see relationship_invite_service.dart.
  if (uri.scheme == 'attune' && uri.host == 'invite') {
    final code = uri.queryParameters['code']?.trim();
    return code == null || code.isEmpty ? null : code;
  }

  // Universal/App Link form: https://invite.attune.barsopus.com/i/<code>.
  if (uri.scheme == 'https' &&
      uri.host == _inviteLinkHost &&
      uri.pathSegments.length == 2 &&
      uri.pathSegments.first == 'i') {
    final code = uri.pathSegments[1].trim();
    return code.isEmpty ? null : code;
  }

  return null;
}

String _redactUri(Uri uri) {
  // Invite codes live in the query string for the attune:// form but in the
  // path itself for the https://invite.attune.barsopus.com/i/<code> form —
  // redact the path there too, not just the query, so codes never hit logs.
  final isInviteLinkHost = uri.host == _inviteLinkHost;
  final path = isInviteLinkHost ? '/[redacted]' : uri.path;
  final base = '${uri.scheme}://${uri.host}$path';
  return uri.hasQuery ? '$base?[redacted]' : base;
}
