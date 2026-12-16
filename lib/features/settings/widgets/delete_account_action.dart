// lib/features/settings/widgets/delete_account_action.dart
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
import 'package:attune/features/settings/data/account_deletion_service.dart';
import 'package:attune/features/subscriptions/presentation/subscription_delete_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared account-deletion confirmation + teardown flow, mirroring
/// LogoutAction and EndRelationshipAction so this — the most irreversible
/// action in the app — goes through the same confirmation-dialog pattern
/// as every other destructive one.
///
/// Implements ATTUNE_MASTER_SPEC.md §10's "User can delete account and all
/// data at any time". The erasure itself is entirely server-side (the
/// `delete-account` edge function); this handles confirmation and the
/// local teardown that must follow it.
class DeleteAccountAction {
  static bool _running = false;

  /// [deleteAccount] and [clearSurfaces] replace the edge-function call
  /// and the device surfaces' clear in tests.
  static void confirmAndDelete(
    BuildContext context, {
    Future<void> Function()? deleteAccount,
    Future<void> Function()? clearSurfaces,
  }) {
    if (_running) return;
    final loc = AppLocalizations.of(context)!;
    var deleted = false;
    String? failure;
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 400.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        // `warning` (not `info`): this is destructive and unrecoverable,
        // matching EndRelationshipAction rather than LogoutAction.
        type: ConfirmationType.warning,
        title: loc.settings_deleteDialogTitle,
        confirmText: loc.settings_deleteDialogConfirm,
        // States plainly what survives and why. §10 retains anonymised
        // shared analysis and safety records, so promising "everything is
        // erased" would be untrue — and a deletion notice is the one place
        // that has to be exact.
        // Spec 3b (R3b-7): includes what deletion does to a shared space.
        message: loc.settings_deleteDialogMessage,
        // Subscriptions phase 2: a plan of their own keeps charging.
        messageFooter: const SubscriptionDeleteNotice(),
        // Settings audit R1: busy while it runs (up to a minute), and only
        // once; a second tap can't start a second deletion.
        onConfirmAsync: () async {
          if (_running) return;
          _running = true;
          final ref = ProviderScope.containerOf(context, listen: false);
          try {
            try {
              await (deleteAccount ?? AccountDeletionService().deleteAccount)();
              deleted = true;
            } catch (error) {
              failure =
                  error is AccountDeletionException && error.message.isNotEmpty
                      ? error.message
                      : loc.settings_deleteFailed;
              return;
            }
            // Settings audit R2: the account is gone from here on, so the
            // teardown always runs in full, and a failed step (sign-out's
            // network call, say) never reads as a failed deletion.
            await _teardown(ref, clearSurfaces ?? clearTogetherDeviceSurfaces);
          } finally {
            _running = false;
          }
        },
        onConfirm: () {
          if (!context.mounted) return;
          if (deleted) {
            context.showSuccessSnackbar(loc.settings_deleteDone);
            context.go(RouteNames.intro);
          } else if (failure != null) {
            context.showErrorSnackbar(failure!);
          }
        },
      ),
    );
  }

  /// The auth user no longer exists, so the retained session now points at
  /// a deleted identity. The same teardown LogoutAction performs is
  /// required here: skipping it would leave the app holding an encrypted
  /// chat cache and user-scoped preferences for an account that is gone.
  /// Each step is on its own, so one failing never skips the rest.
  static Future<void> _teardown(
    ProviderContainer ref,
    Future<void> Function() clearSurfaces,
  ) async {
    try {
      await ref.read(authOperationsProvider).signOut();
    } catch (_) {
      // gotrue drops the local session before its network call; the
      // router is told below either way.
    }
    try {
      // Together's card, lock-screen plan and calendar copy go too —
      // before clearUserData(), which wipes the copy's calendar id.
      await clearSurfaces();
    } catch (_) {}
    // The map's home area, pin choice, tile cache and pin faces too, so
    // the next account on this phone inherits none of them.
    await clearCoupleMapDeviceData().catchError((Object _) {});
    try {
      await ref.read(preferencesServiceProvider).clearUserData();
    } catch (_) {}
    // …and forget this session's opt-ins, as LogoutAction does.
    ref.invalidate(togetherWidgetEnabledProvider);
    ref.invalidate(togetherLiveEnabledProvider);
    ref.invalidate(togetherMirrorEnabledProvider);
    try {
      // Bypass the debounce so the router sees no user at once.
      ref.read(routingNotifierProvider).clearUser();
    } catch (_) {}
  }
}
