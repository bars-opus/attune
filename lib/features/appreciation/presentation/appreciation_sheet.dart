import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart'
    show conversationsProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// "I noticed…" (Spec 7, research 06 B1): the person writes the middle; the
/// form around it is fixed. Sent as an ordinary message into the chat.
Future<bool?> showAppreciationSheet(
  BuildContext context, {
  required String relationshipId,
  required bool offerThankful,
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
        child: AppreciationSheet(
          relationshipId: relationshipId,
          offerThankful: offerThankful,
        ),
      ),
);

class AppreciationSheet extends ConsumerStatefulWidget {
  const AppreciationSheet({
    super.key,
    required this.relationshipId,
    required this.offerThankful,
  });

  final String relationshipId;

  /// Offer "Thankful for you because…" (a device setting; never sent on its
  /// own, only as the chosen words).
  final bool offerThankful;

  @override
  ConsumerState<AppreciationSheet> createState() => _AppreciationSheetState();
}

class _AppreciationSheetState extends ConsumerState<AppreciationSheet> {
  final _controller = TextEditingController();
  final _clientId = const Uuid().v4();
  bool _thankful = false;
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _text =>
      composeAppreciation(_controller.text, thankful: _thankful);

  Future<void> _send() async {
    final text = _text;
    if (text == null) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(appreciationServiceProvider)
          .send(
            relationshipId: widget.relationshipId,
            clientMessageId: _clientId,
            text: text,
          );
      // The note arrives through the chat stream (plan review M10). The
      // conversations list is asked directly (2026-12-15): send_appreciation
      // writes the row on the server, so no client send path tells the list,
      // and this sheet also opens from the timeline with no chat running.
      // The list then hands the row to the chat (see _tellChats).
      if (mounted && ref.exists(conversationsProvider)) {
        ref.read(conversationsProvider.notifier).refreshSoon();
      }
      if (mounted) Navigator.maybePop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.appreciation_sendFailed),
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
    final preview = _text;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.eco_outlined, color: scheme.primary),
                Gap(Spacing.sm.w),
                Flexible(child: Text(l.appreciation_sheetTitle, style: text.titleMedium)),
              ],
            ),
            Gap(Spacing.xs.h),
            Text(
              l.appreciation_sheetHint,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (widget.offerThankful) ...[
              Gap(Spacing.md.h),
              Wrap(
                spacing: Spacing.sm.w,
                children: [
                  ChoiceChip(
                    // The fixed English form the server checks (see morning notes).
                    label: const Text('I noticed you…'), // i18n-ignore
                    selected: !_thankful,
                    onSelected: withSelectionHaptic((_) => setState(() => _thankful = false)),
                  ),
                  ChoiceChip(
                    label: const Text('Thankful for you because…'), // i18n-ignore
                    selected: _thankful,
                    onSelected: withSelectionHaptic((_) => setState(() => _thankful = true)),
                  ),
                ],
              ),
            ],
            Gap(Spacing.md.h),
            AppTextFormField(
              controller: _controller,
              autofocus: true,
              fitContent: true,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              // Read out with the fixed frame (final review M-8).
              label: l.appreciation_whatYouNoticed,
              semanticsLabel: l.appreciation_whatYouNoticed,
              // The fixed English frame the server checks, and examples that
              // read on from it, so they stay English (see morning notes).
              prefixText:
                  _thankful ? 'Thankful for you because ' : 'I noticed you ', // i18n-ignore
              hintText:
                  _thankful
                      ? 'you made the morning easy' // i18n-ignore
                      : "remembered Mum's appointment", // i18n-ignore
              helperText:
                  _controller.text.trim().isNotEmpty && preview == null
                      ? l.appreciation_tooLong
                      : null,
            ),
            if (preview != null) ...[
              Gap(Spacing.sm.h),
              Text(preview, style: text.bodyMedium),
            ],
            Gap(Spacing.md.h),
            FilledButton(
              onPressed: _sending || preview == null ? null : _send,
              child: Text(l.appreciation_send),
            ),
          ],
        ),
      ),
    );
  }
}
