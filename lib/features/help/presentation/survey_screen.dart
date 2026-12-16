import 'package:attune/core/ui/selection_haptic.dart';
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/question_flow.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_colors.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart'
    show FlowErrorLine;
import 'package:attune/features/help/data/feedback_service.dart';
import 'package:attune/features/help/data/survey.dart';
import 'package:attune/features/help/presentation/feedback_screen.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart'
    show coupleMapEnabledProvider;
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/home/home_seams.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The features to ask about, replaceable in tests.
final surveyFeaturesProvider = Provider.autoDispose<List<SurveyFeature>>((ref) {
  final userId = ref.watch(homeAuthProvider).currentUser?.id;
  final home = userId == null ? null : ref.watch(homeStateProvider(userId));
  final path = home?.path;
  return SurveyFeature.forPerson(
    path: path,
    usesDating: path == AppPath.dating || (home?.dating?.enrolled ?? false),
    hasMap: ref.watch(coupleMapEnabledProvider).valueOrNull ?? false,
  );
});

/// Settings -> Send feedback -> Take a short survey (owner 2026-12-01): one
/// question to a page, as onboarding goes, with a count and a bar that
/// fill as it does. Anything can be skipped; a question that follows from
/// an answer is asked only after it. Nothing is kept on the phone.
class SurveyScreen extends ConsumerStatefulWidget {
  const SurveyScreen({super.key});

  @override
  ConsumerState<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends ConsumerState<SurveyScreen>
    with FeedbackSending {
  final _answers = SurveyAnswers();
  final _pages = PageController();
  final _improveHow = TextEditingController();
  final _addFeature = TextEditingController();
  final _anythingElse = TextEditingController();

  /// The pages answered in words, each with its own focus.
  final _wordsFocus = {
    SurveyPage.improveHow: FocusNode(),
    SurveyPage.addFeature: FocusNode(),
    SurveyPage.anythingElse: FocusNode(),
  };

  /// The pages passed, so Back goes where the person came from.
  final List<SurveyPage> _path = [SurveyPage.working];
  bool _turning = false;

  /// Read once: the list never changes under the person.
  late final List<SurveyFeature> _features = ref.read(surveyFeaturesProvider);

  @override
  void initState() {
    super.initState();
    // Read ahead: what to ask about is known by the time it is asked.
    ref.listenManual(surveyFeaturesProvider, (_, __) {});
  }

  SurveyPage get _page => _path.last;

  int get _total => SurveyPage.values.length;

  bool get _isLast => _next(_page) == null;

  SurveyPage? _next(SurveyPage page) {
    for (final p in SurveyPage.values.skip(page.index + 1)) {
      if (_answers.asks(p)) return p;
    }
    return null;
  }

  @override
  void dispose() {
    _pages.dispose();
    _improveHow.dispose();
    _addFeature.dispose();
    _anythingElse.dispose();
    for (final node in _wordsFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// Between two pages: the keyboard goes, unless both are written in (then
  /// it stays up, and [_arrived] moves it across). The button lets go of it
  /// on every press, so it is taken back here before that takes effect.
  void _leaving(SurveyPage from, SurveyPage to) {
    if (_wordsFocus.containsKey(to)) {
      _wordsFocus[from]?.requestFocus();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Settled on a page: one written in is ready to type in.
  void _arrived() => _wordsFocus[_page]?.requestFocus();

  Future<void> _show() async {
    _leaving(_path[_path.length - 2], _page);
    final index = _path.length - 1;
    setState(() => _turning = true);
    SemanticsService.announce(
      AppLocalizations.of(context)!.help_survey_questionOf(
        _page.index + 1,
        _total,
        _title(_page),
      ),
      Directionality.of(context),
    );
    await turnQuestionPage(context, _pages, index);
    if (!mounted) return;
    setState(() => _turning = false);
    _arrived();
  }

  void _forward() {
    if (_turning || busy) return;
    final next = _next(_page);
    if (next == null) {
      unawaited(_finish());
      return;
    }
    setState(() {
      error = null;
      _path.add(next);
    });
    unawaited(_show());
  }

  Future<void> _finish() async {
    if (_answers.isEmpty) {
      setState(() => error = AppLocalizations.of(context)!.help_survey_answerOne);
      SemanticsService.announce(error!, Directionality.of(context));
      return;
    }
    await send(
      () => ref.read(feedbackServiceProvider).survey(_answers.toJson()),
    );
  }

  Future<void> _back() async {
    if (_turning || busy) return;
    if (_path.length > 1) {
      _leaving(_page, _path[_path.length - 2]);
      setState(() {
        error = null;
        _turning = true;
      });
      await turnQuestionPage(context, _pages, _path.length - 2);
      if (!mounted) return;
      setState(() {
        _path.removeLast();
        _turning = false;
      });
      _arrived();
      return;
    }
    await _leave();
  }

  Future<void> _leave() async {
    if (busy) return;
    if (!_answers.isEmpty) {
      final leave = await ConfirmationDialog.show(
        context: context,
        type: ConfirmationType.info,
        title: AppLocalizations.of(context)!.help_survey_leaveTitle,
        message: AppLocalizations.of(context)!.help_survey_leaveBody,
        confirmText: AppLocalizations.of(context)!.help_survey_leave,
        cancelText: AppLocalizations.of(context)!.help_survey_keepGoing,
      );
      if (!leave) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  String _title(SurveyPage page) => switch (page) {
    SurveyPage.working => AppLocalizations.of(context)!.help_survey_q_working,
    SurveyPage.withoutIt =>
      AppLocalizations.of(context)!.help_survey_q_withoutIt,
    SurveyPage.usesMost => AppLocalizations.of(context)!.help_survey_q_usesMost,
    SurveyPage.likesLeast => AppLocalizations.of(context)!.help_survey_q_likesLeast,
    SurveyPage.leastWhy =>
      AppLocalizations.of(context)!.help_survey_q_leastWhy(
        _answers.likesLeast == SurveyFeature.other
            ? AppLocalizations.of(context)!.help_survey_it
            : _answers.likesLeast?.label(AppLocalizations.of(context)!) ??
                AppLocalizations.of(context)!.help_survey_it,
      ),
    SurveyPage.improve => AppLocalizations.of(context)!.help_survey_q_improve,
    SurveyPage.improveHow => AppLocalizations.of(context)!.help_survey_q_improveHow,
    SurveyPage.addFeature => AppLocalizations.of(context)!.help_survey_q_addFeature,
    SurveyPage.recommend =>
      AppLocalizations.of(context)!.help_survey_q_recommend,
    SurveyPage.anythingElse => AppLocalizations.of(context)!.help_survey_q_anythingElse,
  };

  String? _hint(SurveyPage page) => switch (page) {
    SurveyPage.leastWhy => AppLocalizations.of(context)!.help_survey_chooseAny,
    SurveyPage.improve => AppLocalizations.of(context)!.help_survey_chooseUpTo(SurveyAnswers.maxImprove),
    SurveyPage.improveHow => [
      for (final f in _answers.improve) f.label(AppLocalizations.of(context)!),
    ].join(', '),
    SurveyPage.recommend => AppLocalizations.of(context)!.help_survey_scaleHint,
    SurveyPage.addFeature ||
    SurveyPage.anythingElse => AppLocalizations.of(context)!.help_survey_leaveOutPrivate,
    _ => null,
  };

  /// Answers read as plain text, not headings (owner 2026-12-02).
  TextStyle? get _answerStyle => Theme.of(
    context,
  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400);

  List<Widget> _body(SurveyPage page) {
    AppChoiceCard one(String label, bool selected, VoidCallback pick) =>
        AppChoiceCard(
          labelStyle: _answerStyle,
          label: label,
          selected: selected,
          onTap: () => setState(pick),
        );
    switch (page) {
      case SurveyPage.working:
        return [
          for (final v in SurveyWorking.values)
            one(v.label(AppLocalizations.of(context)!), _answers.working == v, () => _answers.working = v),
        ];
      case SurveyPage.withoutIt:
        return [
          for (final v in SurveyWithoutIt.values)
            one(v.label(AppLocalizations.of(context)!), _answers.withoutIt == v, () => _answers.withoutIt = v),
        ];
      case SurveyPage.usesMost:
        return [
          for (final f in _features)
            one(f.label(AppLocalizations.of(context)!), _answers.usesMost == f, () => _answers.usesMost = f),
        ];
      case SurveyPage.likesLeast:
        return [
          one(AppLocalizations.of(context)!.help_survey_nothing, _answers.likesAll, () {
            _answers
              ..likesAll = true
              ..likesLeast = null
              ..leastWhy.clear();
          }),
          for (final f in _features)
            one(f.label(AppLocalizations.of(context)!), _answers.likesLeast == f, () {
              // Another feature's reasons don't carry over.
              if (_answers.likesLeast != f) _answers.leastWhy.clear();
              _answers
                ..likesAll = false
                ..likesLeast = f;
            }),
        ];
      case SurveyPage.leastWhy:
        return [
          for (final why in SurveyWhy.values)
            AppChoiceCard(
              labelStyle: _answerStyle,
              label: why.label(AppLocalizations.of(context)!),
              multiple: true,
              selected: _answers.leastWhy.contains(why),
              onTap:
                  () => setState(() {
                    if (!_answers.leastWhy.remove(why)) {
                      _answers.leastWhy.add(why);
                    }
                  }),
            ),
        ];
      case SurveyPage.improve:
        final full = _answers.improve.length >= SurveyAnswers.maxImprove;
        return [
          for (final f in _features)
            AppChoiceCard(
              labelStyle: _answerStyle,
              label: f.label(AppLocalizations.of(context)!),
              multiple: true,
              selected: _answers.improve.contains(f),
              enabled: !full || _answers.improve.contains(f),
              onTap:
                  () => setState(() {
                    if (!_answers.improve.remove(f)) _answers.improve.add(f);
                  }),
            ),
        ];
      case SurveyPage.improveHow:
        return [_words(page, _improveHow, (v) => _answers.improveHow = v)];
      case SurveyPage.addFeature:
        return [_words(page, _addFeature, (v) => _answers.addFeature = v)];
      case SurveyPage.recommend:
        return [
          _TenScale(
            value: _answers.recommend,
            onChanged: (v) => setState(() => _answers.recommend = v),
          ),
        ];
      case SurveyPage.anythingElse:
        return [_words(page, _anythingElse, (v) => _answers.anythingElse = v)];
    }
  }

  Widget _words(
    SurveyPage page,
    TextEditingController controller,
    ValueChanged<String> set,
  ) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FeedbackWordsField(
            controller: controller,
            focusNode: _wordsFocus[page],
            label: AppLocalizations.of(context)!.help_survey_ownWords,
            onChanged: (v) => setState(() => set(v)),
          ),
          if (SurveyAnswers.tooLong(controller.text)) ...[
            const SizedBox(height: Spacing.sm),
            FlowErrorLine(
              text: AppLocalizations.of(context)!.help_tooLong,
              style: Theme.of(context).textTheme.bodyMedium,
              liveRegion: true,
            ),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (sent) return thanks();
    final step = _page.index + 1;
    final last = _isLast;
    final answered = _answers.answered(_page);
    return QuestionFlowFrame(
      step: step,
      total: _total,
      onBack: _back,
      onClose: _leave,
      closeTooltip: AppLocalizations.of(context)!.help_survey_leaveTooltip,
      controller: _pages,
      pageCount: _path.length,
      pageBuilder:
          (context, i) => QuestionFlowPage(
            key: ValueKey(_path[i]),
            title: _title(_path[i]),
            hint: _hint(_path[i]),
            children: _body(_path[i]),
          ),
      error: error,
      // Skip is the same button until there is an answer: one place to
      // press, page after page.
      buttonLabel:
          last
              ? AppLocalizations.of(context)!.help_send
              : answered
              ? AppLocalizations.of(context)!.help_continue
              : AppLocalizations.of(context)!.help_skip,
      busy: busy,
      onButton: _answers.blocked(_page) ? null : _forward,
    );
  }
}

/// 0 to 10, each a 48 dp circle.
class _TenScale extends StatelessWidget {
  const _TenScale({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Spacing.smMd,
      runSpacing: Spacing.smMd,
      children: [
        for (var i = 0; i <= 10; i++)
          Semantics(
            container: true,
            button: true,
            inMutuallyExclusiveGroup: true,
            checked: value == i,
            label: AppLocalizations.of(context)!.help_survey_outOf10(i),
            onTap: () => onChanged(i),
            child: ExcludeSemantics(
              child: Material(
                color: value == i ? flowAccent(context) : scheme.surface,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    if (value != i) selectionHaptic();
                    onChanged(i);
                  },
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: Text(
                        '$i',
                        // It keeps to its circle.
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              value == i ? scheme.onPrimary : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
