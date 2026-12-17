import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart';
import 'package:attune/features/together/data/together_device_surfaces.dart';

/// "Pause our shared space" (Spec 3a; research 06 §3 F1 (3)): chat becomes
/// read-only for both, nothing new is shared, and nobody is notified.
class PauseRelationshipAction {
  static bool _running = false;

  static void confirmAndPause(
    BuildContext context, {
    required String relationshipId,
    RelationshipLifecycleService? service,
    Future<void> Function()? clearSurfaces,
    VoidCallback? onPaused,
  }) {
    if (_running) return;
    var paused = false;
    String? failure;
    final loc = AppLocalizations.of(context)!;
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 460.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        type: ConfirmationType.info,
        title: loc.relationships_pauseTitle,
        // Paint Ball, Word Hunt, Snakes and Ladders, Chess and Pool are
        // abandoned by their relationship-change triggers; every other
        // game's writes are refused while paused and pick up again on
        // resume.
        message: loc.relationships_pauseMessage,
        confirmText: loc.relationships_pauseConfirm,
        // Settings audit R1: busy while it runs, and only once.
        onConfirmAsync: () async {
          if (_running) return;
          _running = true;
          try {
            await (service ?? RelationshipLifecycleService()).pause(
              relationshipId,
            );
            await (clearSurfaces ?? clearTogetherDeviceSurfaces)();
            paused = true;
          } catch (error) {
            failure =
                error is RelationshipLifecycleException
                    ? (error.alreadyChanged
                        ? loc.relationships_alreadyChanged
                        : loc.relationships_couldntDoThat)
                    : loc.relationships_pauseFailed;
          } finally {
            _running = false;
          }
        },
        onConfirm: () {
          if (paused) {
            if (context.mounted) invalidateRelationshipIds(context);
            onPaused?.call();
            relationshipModeResyncSignal.value++;
            if (context.mounted) context.showSuccessSnackbar(loc.relationships_pausedSnack);
          } else if (failure != null && context.mounted) {
            context.showErrorSnackbar(failure!);
          }
        },
      ),
    );
  }
}
