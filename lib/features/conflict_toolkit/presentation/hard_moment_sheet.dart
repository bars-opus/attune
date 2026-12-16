import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/app/documentations/user_manual/data/hard_moment_docs.dart';
import 'package:attune/features/conflict_toolkit/presentation/toolkit_overflow.dart';

/// Spec 8 (B3; plan review M8): the four tools under one attach entry.
enum HardMomentAction { pause, repair, apology, start }

Future<HardMomentAction?> showHardMomentSheet(BuildContext context) =>
    showModalBottomSheet<HardMomentAction>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const HardMomentSheet(),
    );

class HardMomentSheet extends StatelessWidget {
  const HardMomentSheet({super.key});

  static List<(HardMomentAction, String, String, IconData)> _rows(
    AppLocalizations l,
  ) => [
    (
      HardMomentAction.pause,
      l.toolkit_hm_pause,
      l.toolkit_hm_pauseSub,
      Icons.self_improvement_outlined,
    ),
    (
      HardMomentAction.repair,
      l.toolkit_hm_repair,
      l.toolkit_hm_repairSub,
      Icons.healing_outlined,
    ),
    (
      HardMomentAction.apology,
      l.toolkit_hm_apologise,
      l.toolkit_hm_apologiseSub,
      Icons.edit_note_outlined,
    ),
    (
      HardMomentAction.start,
      l.toolkit_hm_start,
      l.toolkit_hm_startSub,
      Icons.forum_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final rows = _rows(AppLocalizations.of(context)!);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToolkitSheetTitle(
              title: AppLocalizations.of(context)!.toolkit_hm_title,
              subtitle: AppLocalizations.of(context)!.toolkit_hm_subtitle,
              // What a hard moment is, with real situations and the
              // phrases in use (owner 2026-12-16).
              onReadMore:
                  () => BottomSheetUtils.showDocumentationBottomSheet<void>(
                    context: context,
                    showButtons: false,
                    widget: DocumentationTabView(module: HardMomentDocs()),
                  ),
            ),
            Gap(Spacing.md.h),
            // The four together in one flat card, divided (owner 2026-12-16).
            CardInkWell(
              elevation: 0,
              margin: EdgeInsets.zero,
              // The sheet option cards' vertical padding (owner 2026-12-16).
              padding: EdgeInsets.symmetric(
                horizontal: Spacing.md.w,
                vertical: Spacing.lg.h,
              ),
              enableFeedback: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (action, title, subtitle, icon))
                      in rows.indexed)
                    InfoRowWidget(
                      title: title,
                      subtitle: subtitle,
                      icon: icon,
                      showAvatar: false,
                      onTap: () => Navigator.pop(context, action),
                      showDivider: i < rows.length - 1,
                      titleMaxLines: 2,
                      subTitleMaxLines: 3,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
