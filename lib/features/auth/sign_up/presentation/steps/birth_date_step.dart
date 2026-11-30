import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/cupertino_date_time_sheet.dart';
import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_flight.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/submit_once.dart';
import 'package:attune/features/onboarding/domain/home_state.dart' show AppPath;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePickerMode;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A2 · Date of birth (Spec 1 §3.3, amended 2026-11-28): the app's
/// Cupertino date wheel ([showCupertinoDateTimeSheet]), with the three
/// labelled numeric fields one tap away ("Type it instead") and first for
/// screen readers. Still no defaults: the wheel opens on today (or G1's
/// year), and only a date the person scrolls to counts. Checked on the
/// phone; the date leaves it only with complete_sign_up.
class BirthDateStep extends StatefulWidget {
  const BirthDateStep({
    super.key,
    required this.order,
    required this.todayUtc,
    required this.onSubmit,
    this.onBack,
    this.initialDate,
    this.initialYear,
    this.title,
    this.titleBecomesAge = false,
    this.name,
    this.errorText,
    this.path,
    this.errorCount = 0,
  });

  /// A1's name, when this follows it: the title then starts with it, the
  /// name arriving first in green (owner 2026-11-28).
  final String? name;

  /// The path chosen on Welcome: why the date is asked, said for it (owner
  /// 2026-11-28). Null (settings, a guest, no path): the plain hint.
  final AppPath? path;

  final BirthDateOrder order;
  final DateTime todayUtc;
  final DateTime? initialDate;

  /// G1's year, when the guest gate was passed on this phone.
  final int? initialYear;

  /// The valid date. The step stays busy until it has finished.
  final FutureOr<void> Function(DateTime date) onSubmit;

  /// Null: no back button (Spec 1 W3a's catch-up step, §3.15).
  final VoidCallback? onBack;

  /// Spec 1 §3.15: the catch-up step says "Add your date of birth".
  final String? title;

  /// With [title]: a date turns it into the age, "Harold, 30 yrs" (or
  /// "30 yrs" with no [name]), as A2's own does (owner 2026-11-30). Off
  /// in settings, whose title stays.
  final bool titleBecomesAge;

  /// A failed save, shown with its icon under the fields (§2.3); raise
  /// [errorCount] on each failure so it is read out again.
  final String? errorText;
  final int errorCount;

  @override
  State<BirthDateStep> createState() => _BirthDateStepState();
}

class _BirthDateStepState extends State<BirthDateStep> with SubmitOnce {
  final _dayFocus = FocusNode();
  final _monthFocus = FocusNode();
  final _yearFocus = FocusNode();

  late final _day = TextEditingController(
    text: widget.initialDate?.day.toString() ?? '',
  );
  late final _month = TextEditingController(
    text: widget.initialDate?.month.toString() ?? '',
  );
  late final _year = TextEditingController(
    text:
        widget.initialDate?.year.toString() ??
        widget.initialYear?.toString() ??
        '',
  );
  BirthDateError? _error;
  DateTime? _valid;

  /// The wheel's date: only ever one the person chose (or came back to).
  late DateTime? _picked = widget.initialDate;

  /// The three fields instead of the wheel. Set once from the screen
  /// reader setting, then by the person.
  bool? _typed;

  @override
  void initState() {
    super.initState();
    _check(showError: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_typed == null) {
      _typed = MediaQuery.accessibleNavigationOf(context);
      _check(showError: false);
      _opened = true;
    }
  }

  /// Past the first build: a date given before then (coming back to A2) is
  /// not news, so it isn't read out.
  bool _opened = false;

  @override
  void didUpdateWidget(covariant BirthDateStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.errorText;
    if (error != null &&
        (error != oldWidget.errorText ||
            widget.errorCount != oldWidget.errorCount)) {
      SemanticsService.announce(error, Directionality.of(context));
    }
  }

  @override
  void dispose() {
    _dayFocus.dispose();
    _monthFocus.dispose();
    _yearFocus.dispose();
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  ({DateTime? date, BirthDateError? error}) _result() {
    if (_typed ?? false) {
      return validateBirthDate(
        day: _day.text,
        month: _month.text,
        year: _year.text,
        todayUtc: widget.todayUtc,
      );
    }
    final picked = _picked;
    // Nothing chosen yet is not an error: Continue just stays off.
    if (picked == null) return (date: null, error: null);
    return validateBirthDate(
      day: '${picked.day}',
      month: '${picked.month}',
      year: picked.year.toString().padLeft(4, '0'),
      todayUtc: widget.todayUtc,
    );
  }

  /// Opens the wheel between 120 years ago and today. It starts on the
  /// chosen date, else G1's year, else today, so it never offers an adult
  /// date the person didn't pick; scrolling saves as it goes.
  Future<void> _openWheel() {
    final t = widget.todayUtc;
    final today = DateTime(t.year, t.month, t.day);
    final oldest = DateTime(today.year - 120, today.month, today.day);
    final picked = _picked;
    final year = widget.initialYear;
    var start =
        picked != null
            ? DateTime(picked.year, picked.month, picked.day)
            : year != null
            ? DateTime(year, today.month, today.day)
            : today;
    if (start.isAfter(today)) start = today;
    if (start.isBefore(oldest)) start = oldest;
    return showCupertinoDateTimeSheet(
      context: context,
      mode: CupertinoDatePickerMode.date,
      initialDateTime: start,
      minimumDate: oldest,
      maximumDate: today,
      sheetHeight: 350.h,
      onChanged: (v) {
        if (!mounted) return;
        _picked = DateTime.utc(v.year, v.month, v.day);
        _check(showError: false);
      },
    );
  }

  /// Switches between the wheel and the fields, carrying the date across.
  void _switchTyped(bool typed) {
    if (typed) {
      final picked = _picked;
      if (picked != null) {
        _day.text = '${picked.day}';
        _month.text = '${picked.month}';
        _year.text = '${picked.year}';
      }
    } else {
      final typedDate = _result().date;
      if (typedDate != null) _picked = typedDate;
    }
    _typed = typed;
    _error = null;
    _check(showError: false);
    if (typed) {
      // Typing chosen: straight into the first field (owner 2026-11-28).
      final first =
          widget.order == BirthDateOrder.dayMonthYear ? _dayFocus : _monthFocus;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (_typed ?? false)) first.requestFocus();
      });
    } else {
      // Back to the wheel: nothing to type, so the keyboard goes.
      FocusScope.of(context).unfocus();
    }
  }

  void _check({required bool showError}) {
    final result = _result();
    final date = result.date;
    // A new full date: the title now says the age; say it aloud too, as
    // the date line under the fields used to (owner 2026-11-28).
    if (_opened && date != null && date != _valid) {
      final loc = AppLocalizations.of(context)!;
      SemanticsService.announce(
        MyDateFormat.join([
          MyDateFormat.toDate(date),
          loc.flow_dobAge(ageOn(date, widget.todayUtc)),
        ]),
        Directionality.of(context),
      );
    }
    setState(() {
      _valid = result.date;
      if (showError) _error = result.error;
      if (result.date != null) _error = null;
    });
    if (showError && result.error != null) {
      SemanticsService.announce(
        _message(AppLocalizations.of(context)!, result.error!),
        Directionality.of(context),
      );
    }
  }

  void _continue() {
    // A double tap, or Done and Continue together, run this once.
    if (submitting) return;
    _check(showError: true);
    final date = _result().date;
    if (date != null) submitOnce(() => widget.onSubmit(date));
  }

  String _message(AppLocalizations loc, BirthDateError error) =>
      switch (error) {
        BirthDateError.dayRange => loc.flow_dobDayRange,
        BirthDateError.monthRange => loc.flow_dobMonthRange,
        BirthDateError.yearDigits => loc.flow_dobYearDigits,
        BirthDateError.noSuchDate => loc.flow_dobNoSuchDate,
        BirthDateError.future => loc.flow_dobFuture,
        BirthDateError.tooOld => loc.flow_dobCheckYear,
      };

  /// The app's own text field (owner 2026-11-28), its hint the shape of
  /// what goes in it; read out by its full name ("Day of birth").
  Widget _field(
    TextEditingController controller,
    String label,
    String semantics,
    String hint,
    int maxLength,
    FocusNode focus,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // AppTextFormField's own label line, drawn here so the field is read
      // once, by its full name, with nothing said twice.
      Padding(
        padding: EdgeInsets.zero,
        child: ExcludeSemantics(
          child: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              // One line, so the three fields stay level: a narrow
              // "Month" shrinks a little rather than wrap (at very large
              // text the fields stack instead).
              return FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                  fontSize: 14.sp,
                ),
              ),
              );
            },
          ),
        ),
      ),
      SizedBox(height: Spacing.xs.h),
      MergeSemantics(
        child: Semantics(
    label: semantics,
    child: AppTextFormField(
    controller: controller,
    label: '',
    hintText: hint,
    focusNode: focus,
    // A little firmer at rest, so the fields read on the card.
    restingBorderWidth: 1.5,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.next,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(maxLength),
    ],
    onChanged: (_) => _check(showError: false),
    ),
        ),
      ),
    ],
  );

  /// Wheel ⇄ fields: the new one fades and rises in as the old one fades,
  /// the space between them resizing smoothly. Reduce motion: at once.
  Widget _swap(Widget child) {
    final reduce = reduceMotionOf(context);
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 280);
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeInOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder:
            (current, previous) => Stack(
              alignment: AlignmentDirectional.topStart,
              children: [...previous, if (current != null) current],
            ),
        transitionBuilder:
            (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final day = _field(
      _day,
      loc.flow_dobDay,
      loc.flow_dobDaySemantics,
      loc.flow_dobDayHint,
      2,
      _dayFocus,
    );
    final month = _field(
      _month,
      loc.flow_dobMonth,
      loc.flow_dobMonthSemantics,
      loc.flow_dobMonthHint,
      2,
      _monthFocus,
    );
    final year = _field(
      _year,
      loc.flow_dobYear,
      loc.flow_dobYearSemantics,
      loc.flow_dobYearHint,
      4,
      _yearFocus,
    );
    final ordered =
        widget.order == BirthDateOrder.dayMonthYear
            ? [day, month, year]
            : [month, day, year];
    final valid = _valid;
    final typed = _typed ?? false;

    final age =
        valid == null ? null : loc.flow_dobAgeShort(ageOn(valid, widget.todayUtc));
    final answered =
        age != null && (widget.title == null || widget.titleBecomesAge);
    // Under a fixed title the name shows only once the age has replaced it.
    final name = widget.title == null || answered ? widget.name?.trim() : null;
    final named = name != null && name.isNotEmpty;
    return FlowFrame(
      title:
          // A date in: the question becomes the answer, "Harold, 30 yrs"
          // (owner 2026-11-28).
          answered && named
              ? loc.flow_dobTitleAge(name, age)
              : answered && widget.titleBecomesAge
              ? age
              : widget.title ??
                  (named
                      ? loc.flow_dobTitleNamed(name)
                      : loc.flow_dobTitle),
      titleLead: named ? name : null,
      // Flown in from A1's field when it was just typed (owner 2026-11-28).
      titleLeadFlightTag:
          named && widget.title == null ? flowNameFlightTag : null,
      // Types itself in, as Welcome and A1 (owner 2026-11-28).
      typeTitle: true,
      hint: switch (widget.path) {
        AppPath.relationship => loc.flow_dobHintRelationship,
        AppPath.dating => loc.flow_dobHintDating,
        AppPath.justMe => loc.flow_dobHintJustMe,
        null => loc.flow_dobHint,
      },
      onBack: widget.onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wheel and fields swap with a soft fade and rise.
          _swap(
            !typed
                ? _WheelField(
              key: const ValueKey('dob-wheel'),
              label: loc.flow_dobPickerLabel,
              // The date under its label; the age is in the title (owner
              // 2026-11-28).
              value: _picked == null ? null : MyDateFormat.toDate(_picked!),
              placeholder: loc.flow_dobPickerEmpty,
              onTap: _openWheel,
            )
                : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          key: const ValueKey('dob-typed'),
          children: [
          // At large text three fields side by side get too narrow for their
          // labels, so they stack (§2.3). Read under FlowFrame's
          // AllowLargeText: this step's own context has the app's 1.0 clamp.
          // The three fields together on one card, as the wheel's field
          // (owner 2026-11-28, to try).
          CardInkWell(
            key: const ValueKey('dob-fields'),
            margin: EdgeInsets.zero,
            elevation: 0.5,
            borderRadius: BorderRadiusTokens.xlAll,
            borderColor: Colors.transparent,
            color: theme.colorScheme.surface,
            enableFeedback: false,
            // The same space above and below the fields.
            padding: EdgeInsets.symmetric(
              horizontal: Spacing.md.w,
              vertical: Spacing.md.h,
            ),
            child: Builder(
            builder:
                (context) =>
                    MediaQuery.textScalerOf(context).scale(1) > 1.5
                        ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, field) in ordered.indexed) ...[
                              if (i > 0) const SizedBox(height: 12),
                              field,
                            ],
                          ],
                        )
                        : Row(
                          // The fields level, whatever their labels do.
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: ordered[0]),
                            const SizedBox(width: 12),
                            Expanded(child: ordered[1]),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: ordered[2]),
                          ],
                        ),
          ),
          ),
          ],
                ),
          ),
          const SizedBox(height: 4),
          FlowTextLink(
            label: typed ? loc.flow_dobUseWheel : loc.flow_dobTypeInstead,
            alignment: AlignmentDirectional.centerStart,
            onPressed: () => _switchTyped(!typed),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            FlowErrorLine(
              text: _message(loc, _error!),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ] else if (widget.errorText != null) ...[
            const SizedBox(height: 12),
            FlowErrorLine(
              text: widget.errorText!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ],
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_continue,
          busy: submitting,
          // One Continue through the flow (owner 2026-11-28): it glides to
          // the notifications step's place.
          heroTag: flowStartHeroTag,
          // On the wheel nothing can be wrong, so Continue waits for a
          // date; typed, it stays on to say what to fix.
          onPressed: typed || valid != null ? _continue : null,
        ),
      ],
    );
  }
}

/// The wheel's field: a white card like Welcome's, label over the chosen
/// date (or "Choose your date"), opening the wheel on tap.
class _WheelField extends StatelessWidget {
  const _WheelField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = this.value;
    final duration =
        reduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260);
    return Semantics(
      button: true,
      label: label,
      value: value ?? placeholder,
      excludeSemantics: true,
      child: CardInkWell(
        onTap: onTap,
        margin: EdgeInsets.zero,
        elevation: 0.5,
        borderRadius: BorderRadiusTokens.xlAll,
        borderColor: Colors.transparent,
        color: scheme.surface,
        padding: EdgeInsets.symmetric(
          horizontal: Spacing.md.w,
          vertical: Spacing.md.h,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // A new date rolls in over the old one (owner 2026-11-28).
                  AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder:
                        (current, previous) => Stack(
                          alignment: AlignmentDirectional.centerStart,
                          children: [
                            ...previous,
                            if (current != null) current,
                          ],
                        ),
                    transitionBuilder:
                        (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.4),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                    child: Text(
                      value ?? placeholder,
                      key: ValueKey(value),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color:
                            value == null
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.calendar_today_outlined,
              size: IconSizes.md,
              color: scheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
