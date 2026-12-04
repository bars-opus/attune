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
/// [DRAFT] and the launch-readiness test fails while it is reachable.
const safetySelfCheckItems = <String>[
  '[DRAFT] Within the last year, have you been humiliated or emotionally abused in other ways by your partner?',
  '[DRAFT] Within the last year, have you been afraid of your partner?',
  '[DRAFT] Within the last year, have you been raped or forced to have any kind of sexual activity by your partner?',
  '[DRAFT] Within the last year, have you been kicked, hit, slapped or otherwise physically hurt by your partner?',
];

const _choices = <(String, String)>[
  ('yes', 'Yes'),
  ('no', 'No'),
  ('prefer_not', 'Prefer not to say'),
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
  String? _error;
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
      _error = null;
      _page = to;
    });
    SemanticsService.announce(
      'Question ${to + 1} of $_total. ${safetySelfCheckItems[to]}',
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
      _error = null;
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
        _error = "Couldn't send it. Try again.";
      });
      SemanticsService.announce(_error!, Directionality.of(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = _card;
    if (card != null) {
      return Scaffold(
        appBar: CircleAppBar(title: const Text('A private check-in')),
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
      closeTooltip: 'Leave the check-in',
      controller: _pages,
      pageCount: _total,
      pageBuilder:
          (context, i) => QuestionFlowPage(
            key: ValueKey('safety-page-$i'),
            title: safetySelfCheckItems[i],
            hint:
                i == 0
                    ? 'Just for you. Your answers are never stored and never '
                        'shown to anyone, including your partner.'
                    : null,
            children: [
              for (final (key, label) in _choices)
                AppChoiceCard(
                  key: ValueKey('safety-q${i + 1}-$key'),
                  label: label,
                  labelStyle: answerStyle,
                  selected: _answers[i] == key,
                  onTap: () => setState(() => _answers[i] = key),
                ),
            ],
          ),
      error: _error,
      buttonLabel: _page == _total - 1 ? 'Done' : 'Continue',
      busy: _sending,
      onButton: _answers[_page] == null ? null : _forward,
    );
  }

  List<Widget> _after(BuildContext context, String card) {
    final text = Theme.of(context).textTheme;
    void openResources() => context.push(RouteNames.safetyResources);
    return switch (card) {
      'resources' => [
        Text("You don't have to face this alone.", style: text.titleLarge),
        Gap(Spacing.sm.h),
        Text(
          'Support is private and free to reach. You can call, text or read '
          'at your own pace, and leave whenever you need to.',
          style: text.bodyLarge,
        ),
        Gap(Spacing.lg.h),
        FilledButton(
          onPressed: openResources,
          child: const Text('See support options'),
        ),
      ],
      'plain' => [
        Text('Support is here whenever you want it.', style: text.titleMedium),
        Gap(Spacing.md.h),
        OutlinedButton(
          onPressed: openResources,
          child: const Text('Support options'),
        ),
      ],
      _ => [
        Text('Thank you.', style: text.titleMedium),
        Gap(Spacing.md.h),
        OutlinedButton(
          onPressed: () => Navigator.maybePop(context),
          child: const Text('Close'),
        ),
      ],
    };
  }
}
