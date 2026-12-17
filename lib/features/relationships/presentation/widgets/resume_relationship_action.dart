import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart';

/// "Resume our shared space" from Settings while it is paused (settings
/// audit R4): the same resume_relationship call the lifecycle card makes,
/// behind the app's confirmation sheet, busy while it runs.
class ResumeRelationshipAction {
  static bool _running = false;

  static void confirmAndResume(
    BuildContext context, {
    required String relationshipId,
    RelationshipLifecycleService? service,
    VoidCallback? onResumed,
  }) {
    if (_running) return;
    var resumed = false;
    String? failure;
    final loc = AppLocalizations.of(context)!;
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 340.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        type: ConfirmationType.info,
        title: loc.relationships_resumeTitle,
        message: loc.relationships_resumeMessage,
        confirmText: loc.relationships_resumeConfirm,
        onConfirmAsync: () async {
          if (_running) return;
          _running = true;
          try {
            await (service ?? RelationshipLifecycleService()).resume(
              relationshipId,
            );
            resumed = true;
          } catch (error) {
            failure =
                error is RelationshipLifecycleException
                    ? (error.alreadyChanged
                        ? loc.relationships_alreadyChanged
                        : loc.relationships_couldntDoThat)
                    : loc.relationships_resumeFailed;
          } finally {
            _running = false;
          }
        },
        onConfirm: () {
          if (resumed) {
            if (context.mounted) invalidateRelationshipIds(context);
            onResumed?.call();
            relationshipModeResyncSignal.value++;
            if (context.mounted) context.showSuccessSnackbar(loc.relationships_resumedSnack);
          } else if (failure != null && context.mounted) {
            context.showErrorSnackbar(failure!);
          }
        },
      ),
    );
  }
}
