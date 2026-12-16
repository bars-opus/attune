// lib/features/auth/presentation/widgets/logout_action.dart

import 'package:attune/features/couple_map/data/couple_map_device_data.dart';
import 'package:attune/features/together/data/together_device_surfaces.dart';
import 'package:attune/features/together/presentation/together_providers.dart'
    show
        togetherWidgetEnabledProvider,
        togetherLiveEnabledProvider,
        togetherMirrorEnabledProvider;
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/reflection_journal/presentation/journal_sign_out_guard.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared logout confirmation + sign-out flow, so every entry point (Settings,
/// the Opinions tab menu, etc.) goes through the same confirmation copy and
/// the same signOut()/clearUserData()/clearUser() sequence rather than each
/// call site re-implementing it and risking drift.
class LogoutAction {
  static void confirmAndSignOut(BuildContext context) {
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 320.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        type: ConfirmationType.info,
        title: AppLocalizations.of(context)!.auth_logoutTitle,
        confirmText: AppLocalizations.of(context)!.auth_logoutConfirm,
        message: AppLocalizations.of(context)!.auth_logoutMessage,
        onConfirm: () async {
          try {
            final ref = ProviderScope.containerOf(context, listen: false);

            // Journal writing not yet on the server is sent first; if some
            // still isn't, the person is asked before it is deleted (final
            // review I3). Quick exit never asks.
            if (!await journalReadyToSignOut(context, ref.read)) return;

            // signOut() clears the Supabase session + encrypted chat cache.
            await ref.read(authOperationsProvider).signOut();

            // The card, lock-screen plan and calendar copy must not keep
            // showing this person's plans. Before clearUserData(): the
            // copy's calendar id is one of the settings it wipes.
            await clearTogetherDeviceSurfaces();
            // The map's home area, pin choice, tile cache and pin faces too, so
            // the next account on this phone inherits none of them.
            await clearCoupleMapDeviceData().catchError((Object _) {});

            // Clear user-specific SharedPrefs (keeps theme/language).
            await ref.read(preferencesServiceProvider).clearUserData();

            // …and forget this session's opt-ins (the next person opts in afresh).
            ref.invalidate(togetherWidgetEnabledProvider);
            ref.invalidate(togetherLiveEnabledProvider);
            ref.invalidate(togetherMirrorEnabledProvider);

            // Bypass the 100ms debounce so the router sees null user
            // immediately when context.go fires below.
            ref.read(routingNotifierProvider).clearUser();

            if (context.mounted) {
              context.showSuccessSnackbar(
                AppLocalizations.of(context)!.auth_signedOut,
              );
              context.go(RouteNames.intro);
            }
          } catch (_) {
            // Settings audit R9: a calm line, never the raw error.
            if (context.mounted) {
              context.showErrorSnackbar(
                AppLocalizations.of(context)!.logoutFailed,
              );
            }
          }
        },
      ),
    );
  }
}
