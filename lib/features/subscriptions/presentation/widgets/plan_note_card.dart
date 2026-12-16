import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription_state.dart';
import '../manage_subscription.dart';
import '../paywall_sheet.dart';
import '../subscription_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// One quiet note from the server (design §6, §7): its words, one button,
/// and Dismiss. Never a pop-up, never a countdown; the words are the
/// server's (trial_note_body / subscription_notes_for), so the push and the
/// note say the same thing.
class PlanNoteCard extends ConsumerStatefulWidget {
  const PlanNoteCard({super.key, required this.note});

  final PlanNote note;

  @override
  ConsumerState<PlanNoteCard> createState() => _PlanNoteCardState();
}

class _PlanNoteCardState extends ConsumerState<PlanNoteCard> {
  bool _dismissing = false;

  Future<void> _dismiss() async {
    setState(() => _dismissing = true);
    try {
      await ref
          .read(subscriptionRepositoryProvider)
          .dismissNote(widget.note.key);
      ref.invalidate(subscriptionStateProvider);
    } catch (e) {
      debugPrint('plan_note_dismiss_failed: ${e.runtimeType}');
      if (mounted) setState(() => _dismissing = false);
    }
  }

  void _act(SubscriptionState? state) {
    switch (widget.note.action) {
      case PlanNoteAction.plans:
        final topic =
            state?.relationshipId == null
                ? PaywallTopic.solo
                : PaywallTopic.couples;
        unawaited(showPaywallSheet(context, topic: topic));
      case PlanNoteAction.solo:
        unawaited(showPaywallSheet(context, topic: PaywallTopic.solo));
      case PlanNoteAction.manage:
        unawaited(openManageSubscription(ref, state?.mine));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(subscriptionStateProvider).valueOrNull;
    final mine = state?.mine;
    final label = switch (widget.note.action) {
      PlanNoteAction.plans => AppLocalizations.of(context)!.subscriptions_seePlans,
      PlanNoteAction.solo => AppLocalizations.of(context)!.subscriptions_seeSolo,
      PlanNoteAction.manage =>
        mine == null ? AppLocalizations.of(context)!.subscriptions_manageYourPlan : manageLabel(AppLocalizations.of(context)!, mine),
    };
    return CardInkWell(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: Spacing.sm),
                  child: Text(
                    widget.note.body,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.subscriptions_dismiss,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: _dismissing ? null : _dismiss,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: Spacing.smMd),
          FlowSecondaryButton(label: label, onPressed: () => _act(state)),
        ],
      ),
    );
  }
}

/// The Me home's notes: only the ones for someone no longer in a couple
/// (a Couples cover that ended; the payer's plan for two). Nothing while
/// subscriptions are off, loading or unreadable.
class PlanNotesSlot extends ConsumerWidget {
  const PlanNotesSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionStateProvider).valueOrNull;
    if (state == null || !state.enabled) return const SizedBox.shrink();
    final notes = [
      for (final n in state.notes)
        if (n.kind == PlanNoteKind.coverEnded ||
            n.kind == PlanNoteKind.payerAlone)
          n,
    ];
    if (notes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final n in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.md),
            child: PlanNoteCard(key: ValueKey(n.key), note: n),
          ),
      ],
    );
  }
}
