// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): the
// personal journal's first open asks what it is for. One choice, or Skip;
// either is kept, and it is not asked again. Back is "not now" (final
// review M-7, as the couples journal's setup): nothing is kept, so the
// next open asks again. The answer only picks the first entry's prompt.
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_onboarding_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The gap between one purpose option arriving and the next.
const journalPurposeStagger = Duration(milliseconds: 70);

/// "What would you like this journal for?", shown by the journal in its own
/// place until it is answered or skipped.
class JournalPurposeScreen extends ConsumerStatefulWidget {
  const JournalPurposeScreen({super.key, required this.onNotNow});

  /// Back where the journal can't be left (it is the first route): the
  /// journal shows for the rest of this visit, with nothing kept.
  final VoidCallback onNotNow;

  @override
  ConsumerState<JournalPurposeScreen> createState() =>
      _JournalPurposeScreenState();
}

class _JournalPurposeScreenState extends ConsumerState<JournalPurposeScreen> {
  JournalPurpose? _chosen;
  bool _done = false;

  JournalPurposeController get _controller =>
      ref.read(journalPurposeProvider.notifier);

  // The journal shows once the answer is saved (fix round 1, M-8); until
  // then the button waits.
  Future<void> _continue() async {
    final chosen = _chosen;
    if (chosen == null || _done) return;
    setState(() => _done = true);
    await _controller.choose(chosen);
  }

  Future<void> _skip() async {
    if (_done) return;
    if (mounted) setState(() => _done = true);
    await _controller.skip();
  }

  static String _label(AppLocalizations loc, JournalPurpose purpose) =>
      switch (purpose) {
        JournalPurpose.understand => loc.journalPurpose_understand,
        JournalPurpose.workThrough => loc.journalPurpose_workThrough,
        JournalPurpose.patterns => loc.journalPurpose_patterns,
      };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Leaving (the back button or the system's) keeps nothing.
    return FlowFrame(
      title: loc.journalPurpose_title,
      hint: loc.journalPurpose_hint,
      onBack: () async {
        final left = await Navigator.maybePop(context);
        if (!left && mounted) widget.onNotNow();
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The options arrive one after another (owner 2026-12-04); at
          // rest under reduce motion.
          for (final (i, purpose) in JournalPurpose.values.indexed)
            SettleIn(
              key: ValueKey('journal-purpose-${purpose.key}'),
              duration: kSettleDuration + journalPurposeStagger * i,
              child: AppChoiceCard(
                large: true,
                centered: true,
                labelStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.normal,
                ),
                label: _label(loc, purpose),
                selected: _chosen == purpose,
                onTap: () {
                  if (!_done) setState(() => _chosen = purpose);
                },
              ),
            ),
        ],
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_continue,
          busy: _done,
          onPressed: _chosen == null ? null : _continue,
        ),
        FlowTextLink(
          label: loc.journalPurpose_skip,
          alignment: AlignmentDirectional.centerStart,
          onPressed: _skip,
        ),
      ],
    );
  }
}
