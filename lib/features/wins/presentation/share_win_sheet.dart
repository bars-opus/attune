import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show partnerNameProvider;
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Share a win" (Spec 7, research 06 B2): a shared highlight; the partner
/// sees an in-app card to ask about it. Nothing is pushed.
Future<bool?> showShareWinSheet(
  BuildContext context, {
  required String relationshipId,
  String? initialTitle,
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  // The drag handle, as other sheets (owner 2026-12-12).
  showDragHandle: true,
  builder:
      (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ShareWinSheet(
          relationshipId: relationshipId,
          initialTitle: initialTitle,
        ),
      ),
);

class ShareWinSheet extends ConsumerStatefulWidget {
  const ShareWinSheet({
    super.key,
    required this.relationshipId,
    this.initialTitle,
  });

  final String relationshipId;

  /// A title to start from (a goal reached in Planning); null starts empty.
  final String? initialTitle;

  @override
  ConsumerState<ShareWinSheet> createState() => _ShareWinSheetState();
}

class _ShareWinSheetState extends ConsumerState<ShareWinSheet> {
  late final _title = TextEditingController(text: widget.initialTitle);
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    setState(() => _sending = true);
    try {
      await ref
          .read(togetherRepositoryProvider)
          .shareAWin(
            widget.relationshipId,
            title: _title.text.trim(),
            note: _note.text.trim(),
          );
      if (mounted) Navigator.maybePop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.wins_shareFailed),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final ready = _title.text.trim().isNotEmpty;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events_outlined, color: scheme.primary),
                Gap(Spacing.sm.w),
                Flexible(child: Text(l.wins_shareTitle, style: text.titleMedium)),
              ],
            ),
            Gap(Spacing.xs.h),
            Text(
              // The calendar, and the partner by name (owner 2026-12-16).
              l.wins_shareIntro(
                ref.watch(partnerNameProvider).valueOrNull ??
                    l.together_yourPartnerLower,
              ),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            Gap(Spacing.md.h),
            AppTextFormField(
              key: const ValueKey('win-title'),
              label: l.wins_whatHappened,
              semanticsLabel: l.wins_whatHappened,
              fitContent: true,
              textInputAction: TextInputAction.done,
              controller: _title,
              autofocus: true,
              maxLength: 80,
              onChanged: (_) => setState(() {}),
            ),
            AppTextFormField(
              key: const ValueKey('win-note'),
              label: l.wins_anythingToAdd,
              semanticsLabel: l.wins_anythingToAdd,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              controller: _note,
              maxLength: 300,
              maxLines: 3,
              minLines: 1,
            ),
            Gap(Spacing.md.h),
            FilledButton(
              onPressed: _sending || !ready ? null : _share,
              child: Text(l.wins_share),
            ),
          ],
        ),
      ),
    );
  }
}
