import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/conflict_toolkit/data/toolkit_texts.dart';
import 'package:attune/features/conflict_toolkit/presentation/toolkit_overflow.dart';

/// Spec 8 (B3 (d)): what happened, how it felt, what I need, what I'm
/// asking; assembled into the composer, never sent by itself.
Future<String?> showStartConversationSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      // 750 tall (owner 2026-12-16); the keyboard's room is kept inside
      // the scroll, so a field can always scroll up above it.
      builder:
          (context) => SizedBox(
            height: 750.h,
            child: const StartConversationSheet(),
          ),
    );

class StartConversationSheet extends StatefulWidget {
  const StartConversationSheet({super.key});

  @override
  State<StartConversationSheet> createState() => _StartConversationSheetState();
}

class _StartConversationSheetState extends State<StartConversationSheet> {
  final _observation = TextEditingController();
  final _feeling = TextEditingController();
  final _request = TextEditingController();
  String? _need;

  @override
  void dispose() {
    for (final c in [_observation, _feeling, _request]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _text => assembleConversationStart(
    AppLocalizations.of(context)!,
    observation: _observation.text,
    feeling: _feeling.text,
    need: _need,
    request: _request.text,
  );

  Widget _field(
    TextEditingController c,
    String key,
    String label,
    String prefix,
  ) => Padding(
    padding: EdgeInsets.only(top: Spacing.sm.h),
    child: AppTextFormField(
      key: Key(key),
      controller: c,
      onChanged: (_) => setState(() {}),
      label: label,
      semanticsLabel: label,
      prefixText: prefix,
      fitContent: true,
      textInputAction: TextInputAction.done,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final preview = _text;
    // A tap outside a field puts the keyboard away (owner 2026-12-16).
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Spacing.lg.w).copyWith(
          bottom: Spacing.lg.w + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToolkitSheetTitle(
              title: AppLocalizations.of(context)!.toolkit_hm_start,
              subtitle: AppLocalizations.of(context)!.toolkit_start_subtitle,
            ),
            _field(_observation, 'start-observation', AppLocalizations.of(context)!.toolkit_start_whatHappened, AppLocalizations.of(context)!.toolkit_start_whenPrefix),
            _field(_feeling, 'start-feeling', AppLocalizations.of(context)!.toolkit_start_howFelt, AppLocalizations.of(context)!.toolkit_start_feelPrefix),
            Gap(Spacing.md.h),
            Text(AppLocalizations.of(context)!.toolkit_start_whatNeed, style: text.labelLarge),
            Gap(Spacing.xs.h),
            Wrap(
              spacing: Spacing.sm.w,
              runSpacing: Spacing.xs.h,
              children: [
                for (final entry in conversationNeeds(AppLocalizations.of(context)!).entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _need == entry.key,
                    onSelected:
                        withSelectionHaptic((on) => setState(() => _need = on ? entry.key : null)),
                  ),
              ],
            ),
            _field(_request, 'start-request', AppLocalizations.of(context)!.toolkit_start_whatAsking, AppLocalizations.of(context)!.toolkit_start_wouldYouPrefix),
            if (preview != null) ...[
              Gap(Spacing.md.h),
              Text(preview, style: text.bodyMedium),
            ],
            Gap(Spacing.md.h),
            FilledButton(
              onPressed:
                  preview == null
                      ? null
                      : () => Navigator.pop(context, preview),
              child: Text(AppLocalizations.of(context)!.toolkit_addToMessage),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
