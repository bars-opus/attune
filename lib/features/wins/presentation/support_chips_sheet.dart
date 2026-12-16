import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

/// Spec 7 (research 06 B9 (b); plan ruling P7): say what kind of support you
/// want. Each chip puts a fixed, editable line in the composer; nothing is
/// sent until the person sends it.
/// Chip label -> the line it puts in the composer.
Map<String, String> supportDrafts(AppLocalizations l) => {
  l.wins_supportVent: l.wins_supportVentDraft,
  l.wins_supportDecide: l.wins_supportDecideDraft,
  l.wins_supportSit: l.wins_supportSitDraft,
};

Future<String?> showSupportChipsSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      builder:
          (context) => SupportChipsSheet(
            onPick: (draft) => Navigator.pop(context, draft),
          ),
    );

class SupportChipsSheet extends StatelessWidget {
  const SupportChipsSheet({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.wins_supportTitle, style: text.titleMedium),
            Gap(Spacing.md.h),
            Wrap(
              spacing: Spacing.sm.w,
              runSpacing: Spacing.sm.h,
              children: [
                for (final e in supportDrafts(l).entries)
                  ActionChip(
                    label: Text(e.key),
                    onPressed: () => onPick(e.value),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
