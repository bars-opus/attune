import 'package:attune/features/subscriptions/data/purchases_identity.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart' show journalOutboxStarterProvider;
import 'package:attune/app/feature_flag_refresher.dart';
import 'dart:async';

import 'package:attune/app/app_shell.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/device/install_id.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/features/auth/sign_up/presentation/sign_up_flags.dart';
import 'package:attune/core/providers/theme_provider.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/features/chat/presentation/state/chat_outbox_drainer.dart';
import 'package:attune/features/couple_map/widget/presentation/couple_widget_publisher.dart';
import 'package:attune/features/location/presentation/live/live_location_startup.dart';
import 'package:attune/features/stories/presentation/state/story_outbox_triggers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/app/text_scale_policy.dart';

/// The app's translations, plus the rich-text editor's (Planning). Quill's
/// own dialogs and menus (link, copy/paste) open in overlays outside any
/// local wrapper, so its translations must be registered app-wide.
const appLocalizationsDelegates = [
  ...AppLocalizations.localizationsDelegates,
  FlutterQuillLocalizations.delegate,
];

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(localeNotifierProvider.notifier).initialize();
    });
    // Spec 2 W4b (§3.3.4): this install's id exists from the first launch,
    // for everyone (so its presence says nothing about Dating).
    Future.microtask(() {
      if (!mounted) return;
      unawaited(ref.read(installIdStoreProvider).ensure());
    });
    Future.microtask(() {
      if (!mounted) return;
      ref.read(oneSignalServiceProvider).initialize();
      // Subscriptions Phase 2: RevenueCat follows the signed-in person.
      ref.read(purchasesIdentityProvider);
    });
    // Sends what was typed offline for chats that are not open, on resume and
    // when connectivity returns (chat W1a #1).
    Future.microtask(() {
      if (!mounted) return;
      ref.read(chatOutboxDrainerProvider);
    });
    // Posts queued stories on resume, reconnect and sign-in, without waiting
    // for Conversations to mount (stories Wave 2, P1).
    Future.microtask(() {
      if (!mounted) return;
      ref.read(storyOutboxTriggersProvider);
    });
    // Journal writing queued in an earlier run goes up (and gets its
    // reflection, the crisis check) without the journal being opened; a
    // no-op when nothing is queued (journal final review I2).
    Future.microtask(() {
      if (!mounted) return;
      ref.read(journalOutboxStarterProvider);
    });
    // Send location fix pass (final review I-2, I-3): a live share this
    // phone started resumes at app start, and owed stops are sent, without
    // the chat being opened; again on resume, reconnect and sign-in.
    Future.microtask(() {
      if (!mounted) return;
      ref.read(liveLocationStartupProvider).start();
    });
    // The home-screen distance widget: costs nothing unless opted in.
    Future.microtask(() {
      if (!mounted) return;
      unawaited(ref.read(coupleWidgetPublisherProvider).startIfEnabled());
    });
    // Fire-and-forget preload so first send/receive has no cold-start latency.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(soundServiceProvider).preload();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Spec 1 W2a (§5.3, §5.4): the router's sign-in flow follows the live
    // public config once it has been read.
    ref.watch(routingFlowV2SyncProvider);
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(currentLocaleProvider);
    // Spec 1 W10a: the root text clamp (1.0 unless text_scale_v2 is on).
    final textScaleCap = ref.watch(textScaleCapProvider);

    return ScreenUtilConfig.builder(
      builder: (context) {
        return MaterialApp.router(
          title: 'Attune', // i18n-ignore
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          // The root shell (Spec 2): lock gate, privacy cover, quick exit.
          // Flags re-read on resume and sign-in (sync audit 2026-10-18).
          builder:
              (context, child) => FeatureFlagRefresher(
                child: appShell(
                  router: router,
                  maxTextScale: textScaleCap,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
        );
      },
    );
  }
}
