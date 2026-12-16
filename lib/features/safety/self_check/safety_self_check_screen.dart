import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/safety/self_check/safety_self_check_service.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/question_flow.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The four items: HARK's published wording, "within the last year"
/// (plan review M1). Clinician authorship pending, so every line is marked
/// [DRAFT] in the ARB (safety_checkItem*).
List<String> safetySelfCheckItems(AppLocalizations l) => [
  l.safety_checkItemEmotional,
  l.safety_checkItemAfraid,
  l.safety_checkItemSexual,
  l.safety_checkItemPhysical,
];

List<(String, String)> _choices(AppLocalizations l) => [
  ('yes', l.safety_checkYes),
  ('no', l.safety_checkNo),
  ('prefer_not', l.safety_checkPreferNot),
];

/// Spec 8 (research 06 F14). Just for this person; the answers are never
/// stored and never shown again, here or anywhere.
class SafetySelfCheckScreen extends ConsumerStatefulWidget {
  const SafetySelfCheckScreen({super.key, required this.relationshipId});

  // Opened by constructor only (safety_self_check_row.dart): no route, so
  // no deep link can open it.

  final String relationshipId;

  @override
  ConsumerState<SafetySelfCheckScreen> createState() =>
      _SafetySelfCheckScreenState();
}

class _SafetySelfCheckScreenState extends ConsumerState<SafetySelfCheckScreen> {
  final _answers = <int, String>{};
  final _pages = PageController();
  bool _sending = false;
  bool _turning = false;
  bool _sendFailed = false;
  String? _card;

  /// 0-based: the question on screen.
  int _page = 0;

  static const _total = 4;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _turn(int to) async {
    setState(() {
      _turning = true;
      _sendFailed = false;
      _page = to;
    });
    SemanticsService.announce(
      AppLocalizations.of(context)!.safety_checkAnnounce(
        to + 1,
        _total,
        safetySelfCheckItems(AppLocalizations.of(context)!)[to],
      ),
      Directionality.of(context),
    );
    await turnQuestionPage(context, _pages, to);
    if (mounted) setState(() => _turning = false);
  }

  void _forward() {
    if (_turning || _sending || _answers[_page] == null) return;
    if (_page < _total - 1) {
      _turn(_page + 1);
    } else {
      _done();
    }
  }

  /// Back a question, or out: the answers were never kept, so nothing is
  /// asked first.
  void _back() {
    if (_turning || _sending) return;
    if (_page > 0) {
      _turn(_page - 1);
    } else {
      _leave();
    }
  }

  /// pop, never maybePop: the frame's PopScope sends a maybePop back to
  /// [_back], which on the first question would call it again for ever.
  void _leave() {
    if (_sending) return;
    Navigator.of(context).pop();
  }

  Future<void> _done() async {
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final card = await ref.read(safetySelfCheckServiceProvider).submit(
        widget.relationshipId,
        {for (var i = 0; i < _total; i++) 'q${i + 1}': _answers[i]!},
      );
      if (!mounted) return;
      // The answers leave memory with the questions.
      setState(() {
        _answers.clear();
        _card = card;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendFailed = true;
      });
      SemanticsService.announce(
        AppLocalizations.of(context)!.safety_checkSendFailed,
        Directionality.of(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final card = _card;
    if (card != null) {
      return Scaffold(
        appBar: CircleAppBar(title: Text(l.safety_checkTitle)),
        body: ListView(
          padding: EdgeInsets.all(Spacing.lg.w),
          children: _after(context, card),
        ),
      );
    }
    // One question to a page, as the survey asks (owner 2026-12-02).
    final answerStyle = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400);
    return QuestionFlowFrame(
      step: _page + 1,
      total: _total,
      onBack: _back,
      onClose: _leave,
      closeTooltip: l.safety_checkLeave,
      controller: _pages,
      pageCount: _total,
      pageBuilder:
          (context, i) => QuestionFlowPage(
            key: ValueKey('safety-page-$i'),
            title: safetySelfCheckItems(l)[i],
            hint:
                i == 0
                    ? l.safety_checkPrivacyHint
                    : null,
            children: [
              for (final (key, label) in _choices(l))
                AppChoiceCard(
                  key: ValueKey('safety-q${i + 1}-$key'),
                  label: label,
                  labelStyle: answerStyle,
                  selected: _answers[i] == key,
                  onTap: () => setState(() => _answers[i] = key),
                ),
            ],
          ),
      error: _sendFailed ? l.safety_checkSendFailed : null,
      buttonLabel: _page == _total - 1 ? l.commonDone : l.commonContinue,
      busy: _sending,
      onButton: _answers[_page] == null ? null : _forward,
    );
  }

  List<Widget> _after(BuildContext context, String card) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;
    void openResources() => context.push(RouteNames.safetyResources);
    return switch (card) {
      'resources' => [
        Text(l.safety_checkResourcesTitle, style: text.titleLarge),
        Gap(Spacing.sm.h),
        Text(
          l.safety_checkResourcesBody,
          style: text.bodyLarge,
        ),
        Gap(Spacing.lg.h),
        FilledButton(
          onPressed: openResources,
          child: Text(l.safety_checkSeeSupport),
        ),
      ],
      'plain' => [
        Text(l.safety_checkPlainTitle, style: text.titleMedium),
        Gap(Spacing.md.h),
        OutlinedButton(
          onPressed: openResources,
          child: Text(l.safety_checkSupportOptions),
        ),
      ],
      _ => [
        Text(l.safety_checkThanks, style: text.titleMedium),
        Gap(Spacing.md.h),
        OutlinedButton(
          onPressed: () => Navigator.maybePop(context),
          child: Text(l.flow_close),
        ),
      ],
    };
  }
}
