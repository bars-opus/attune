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
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 460.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        type: ConfirmationType.info,
        title: 'Pause your shared space?',
        message:
            'Chat becomes read-only for both of you and nothing new is shared. '
            'Stories and the story calendar are hidden for both of you until you resume. '
            'Either of you can resume or end it within 30 days. '
            // Paint Ball, Word Hunt, Snakes and Ladders, Chess and Pool are
            // abandoned by their relationship-change triggers; every other
            // game's writes are refused while paused and pick up again on
            // resume.
            'Paint Ball, Word Hunt, Snakes and Ladders, Chess and Pool end; other '
            'games wait. '
            "Your partner won't get a notification.",
        confirmText: 'Pause',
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
                    ? error.message
                    : "Couldn't pause. Please try again.";
          } finally {
            _running = false;
          }
        },
        onConfirm: () {
          if (paused) {
            if (context.mounted) invalidateRelationshipIds(context);
            onPaused?.call();
            relationshipModeResyncSignal.value++;
            if (context.mounted) context.showSuccessSnackbar('Paused.');
          } else if (failure != null && context.mounted) {
            context.showErrorSnackbar(failure!);
          }
        },
      ),
    );
  }
}
