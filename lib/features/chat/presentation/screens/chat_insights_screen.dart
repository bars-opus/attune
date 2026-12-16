import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/feedback/error_state.dart';
import 'package:attune/core/widgets/feedback/empty_state.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'dart:async';

import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/premium_notice.dart';
import 'package:attune/features/subscriptions/presentation/widgets/trial_use_noter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ChatInsightsScreen extends StatelessWidget {
  const ChatInsightsScreen({
    super.key,
    required this.relationshipId,
    required this.partnerName,
  });

  final String relationshipId;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CircleAppBar(title: Text(AppLocalizations.of(context)!.chat_insightsTitle(partnerName))),
      body: ChatInsightsView(relationshipId: relationshipId, active: true),
    );
  }
}

/// The insights list on its own: the page above, or the Insights tab in
/// Chat details (owner 2026-12-09). Unread insights are marked read only
/// while [active] (the tab actually showing), never just because a tab
/// view built it.
class ChatInsightsView extends ConsumerStatefulWidget {
  const ChatInsightsView({
    super.key,
    required this.relationshipId,
    required this.active,
    this.inNestedScroll = false,
  });

  final String relationshipId;
  final bool active;

  /// Inside Chat details' NestedScrollView: starts below its tab bar.
  final bool inNestedScroll;

  @override
  ConsumerState<ChatInsightsView> createState() => _ChatInsightsViewState();
}

class _ChatInsightsViewState extends ConsumerState<ChatInsightsView> {
  bool _markedViewed = false;
  ProviderSubscription<AsyncValue<List<ChatInsightItem>>>? _subscription;
  ProviderSubscription<PremiumAccess>? _planSubscription;

  @override
  void initState() {
    super.initState();
    _subscription = ref.listenManual<AsyncValue<List<ChatInsightItem>>>(
      chatInsightsProvider(widget.relationshipId),
      (_, next) => _markViewed(next.valueOrNull),
      fireImmediately: true,
    );
    // Subscriptions phase 3: new insights are marked seen only once the
    // plan is known to cover them (else they would show for free later).
    _planSubscription = ref.listenManual<PremiumAccess>(
      premiumAccessProvider,
      (_, __) => _markViewed(
        ref.read(chatInsightsProvider(widget.relationshipId)).valueOrNull,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant ChatInsightsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _markViewed(
        ref.read(chatInsightsProvider(widget.relationshipId)).valueOrNull,
      );
    }
  }

  void _markViewed(List<ChatInsightItem>? insights) {
    if (!widget.active || _markedViewed || insights == null) return;
    final allowed = premiumSettledAllows(
      ProviderScope.containerOf(context, listen: false),
      PremiumNeed.couples,
    );
    if (allowed != true) return;
    final unreadIds =
        insights.where((item) => item.isUnread).map((item) => item.id).toList();
    if (unreadIds.isEmpty) return;
    _markedViewed = true;
    unawaited(() async {
      await ref.read(chatContextRepositoryProvider).markInsightsViewed(unreadIds);
      ref.invalidate(chatHeaderSnapshotProvider(widget.relationshipId));
      ref.invalidate(chatInsightsProvider(widget.relationshipId));
    }());
  }

  @override
  void dispose() {
    _subscription?.close();
    _planSubscription?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insightsAsync = ref.watch(
      chatInsightsProvider(widget.relationshipId),
    );
    // Subscriptions phase 3: without Couples, insights already seen stay
    // (made stays); new ones wait behind one Plus card.
    final locked = !ref.watch(premiumAccessProvider).allows(PremiumNeed.couples);

    Widget filling(Widget child) => SliverFillRemaining(
      hasScrollBody: false,
      child: Center(child: child),
    );

    return CustomScrollView(
      slivers: [
        if (widget.inNestedScroll)
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),
        ...insightsAsync.when(
          data: (all) {
            final insights =
                locked ? all.where((i) => !i.isUnread).toList() : all;
            final held = all.length - insights.length;
            if (held > 0) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList.separated(
                    itemCount: insights.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder:
                        (context, index) =>
                            index == 0
                                ? PremiumNotice(
                                  message: AppLocalizations.of(context)!.chat_insightsPlus,
                                )
                                : _insightCard(context, insights[index - 1]),
                  ),
                ),
              ];
            }
            if (insights.isEmpty) {
              return [
                filling(
                  EmptyStateWidget(
                    type: EmptyStateType.custom,
                    icon: Icons.lightbulb_outline,
                    title: AppLocalizations.of(context)!.chat_insightsEmptyTitle,
                    subtitle:
                        AppLocalizations.of(context)!.chat_insightsEmptyBody,
                    compact: false,
                  ),
                ),
              ];
            }
            return [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: insights.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  // Phase 4: insights shown during the free month are
                  // named in its reminders (to this person only).
                  itemBuilder: (context, index) =>
                      index == 0
                          ? TrialUseNoter(
                            feature: TrialFeature.insights,
                            child: _insightCard(context, insights[index]),
                          )
                          : _insightCard(context, insights[index]),
                ),
              ),
            ];
          },
          loading: () => [filling(const CircularProgressIndicator())],
          error: (_, __) => [
            filling(
              ErrorStateWidget(
                title: AppLocalizations.of(context)!.chat_insightsErrorTitle,
                subtitle: AppLocalizations.of(context)!.chat_insightsErrorBody,
                onPrimaryAction:
                    () => ref.invalidate(
                      chatInsightsProvider(widget.relationshipId),
                    ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _insightCard(BuildContext context, ChatInsightItem insight) {
    return CardInkWell(
      margin: EdgeInsets.zero,
      enableFeedback: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                insight.isUnread
                    ? Icons.mark_chat_unread_outlined
                    : Icons.lightbulb_outline,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _labelForType(insight.type),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                _formatDate(insight.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(insight.body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  String _labelForType(String type) {
    switch (type) {
      case 'translator_pattern':
        return AppLocalizations.of(context)!.chat_insightTranslator;
      default:
        return AppLocalizations.of(context)!.chat_insightGeneric;
    }
  }

  String _formatDate(DateTime value) {
    final month = _monthNames[value.month - 1];
    return '$month ${value.day}';
  }
}

const _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
