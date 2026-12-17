// The one sheet for an item's details (plan
// docs/superpowers/plans/2026-12-04-planning-workspace-round1.md, Task 8):
// the checklist's tap and the To-dos list's "Edit details" both open it.
// With `planning_workspace_r1` off it shows only today's four fields.
import 'dart:math' as math;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/dictation/dictation_machine.dart'
    show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/glass/glass.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/form_section_card.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/wheel_picker_sheet.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_money.dart';
import '../../domain/planning_item_details.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'planning_contact_widgets.dart';

/// What Save answers. [askPartner]: the caller asks the partner (Task 2's
/// ask) after saving, instead of assigning them outright.
typedef PlanningItemEdit =
    ({
      String text,
      String? section,
      String? assignedTo,
      DateTime? dueDate,
      PlanningItemDetails details,
      bool askPartner,
    });

/// The owner a save of [edit] writes. Asking keeps [item]'s owner (the ask
/// hands it over with its own push), except with Take turns on: the turns
/// need a member owner, so an item with none (Us) or an ex-member's is
/// saved as [me]'s, then asked (review I2).
String? planningEditOwner(
  PlanningItem item,
  PlanningItemEdit edit, {
  required String? me,
  required List<PlanningMember> members,
}) {
  if (!edit.askPartner) return edit.assignedTo;
  final memberOwned = members.any((m) => m.id == item.assignedTo);
  return edit.details.takeTurns && !memberOwned ? me : item.assignedTo;
}

/// Opens the details sheet for [item]. [asks]: whether "Ask {partner}" is
/// offered (checklist items). Put away: null.
Future<PlanningItemEdit?> showPlanningItemDetails(
  BuildContext context, {
  required String relationshipId,
  required PlanningItem item,
  required List<PlanningMember> members,
  required String meId,
  required bool asks,
  List<String>? aisles,
  String? aisle,
  String? currency,
  VoidCallback? onDelete,
}) => showModalBottomSheet<PlanningItemEdit>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  // Tall but not full screen (owner 2026-12-08): 700, or 90% of a
  // shorter screen.
  builder:
      (sheetContext) => SizedBox(
        height: math.min(700, MediaQuery.sizeOf(sheetContext).height * 0.9),
        child: PlanningItemDetailsSheet(
          relationshipId: relationshipId,
          item: item,
          members: members,
          meId: meId,
          asks: asks,
          aisles: aisles,
          aisle: aisle,
          currency: currency,
          onDelete: onDelete,
        ),
      ),
);

enum _RepeatKind { never, daily, weekly, monthly, days }

const _units = ['pcs', 'kg', 'g', 'L', 'ml', 'pack'];

/// Weekday [d] (1 = Monday) in the app's language: full, or short.
String _weekdayName(BuildContext context, int d, {bool short = false}) {
  final locale = Localizations.localeOf(context).toString();
  // 1 Jan 2024 was a Monday.
  final day = DateTime(2024, 1, d);
  return (short ? DateFormat.E(locale) : DateFormat.EEEE(locale)).format(day);
}
const _maxSteps = 20;

class PlanningItemDetailsSheet extends ConsumerStatefulWidget {
  const PlanningItemDetailsSheet({
    super.key,
    required this.relationshipId,
    required this.item,
    required this.members,
    required this.meId,
    required this.asks,
    this.aisles,
    this.aisle,
    this.currency,
    this.onDelete,
  });

  final String relationshipId;
  final PlanningItem item;
  final List<PlanningMember> members;
  final String meId;
  final bool asks;

  /// Round 3, a shopping list: the aisles to choose from (replacing the
  /// Section field) and the one it is in now ([aisle]).
  final List<String>? aisles;
  final String? aisle;

  /// Round 3, a shopping list: the plan's currency; non-null shows Price.
  final String? currency;

  /// Delete, at the foot of the sheet (owner 2026-12-08): the sheet closes,
  /// then this removes the item (with the list's Undo). Null hides it.
  final VoidCallback? onDelete;

  @override
  ConsumerState<PlanningItemDetailsSheet> createState() =>
      _PlanningItemDetailsSheetState();
}

class _PlanningItemDetailsSheetState
    extends ConsumerState<PlanningItemDetailsSheet> {
  PlanningItemDetails get _base => widget.item.details;

  late final _text = DictationTextEditingController(
    text: widget.item.text,
    maxCodePoints: 500,
  );
  late final _section = TextEditingController(text: widget.item.section ?? '');
  late final _quantity = TextEditingController(
    text: _quantityText(_base.quantity),
  );
  late final _notes = DictationTextEditingController(
    text: _base.notes ?? '',
    maxCodePoints: 2000,
  );
  final _step = TextEditingController();
  final _stepFocus = FocusNode();

  late String? _aisle = widget.aisle ?? widget.item.section;
  late final _price = TextEditingController(
    text:
        _base.priceMinor == null || widget.currency == null
            ? ''
            : formatPlanningMoney(_base.priceMinor!, widget.currency!).replaceAll(RegExp(r'[^0-9.,]'), ''),
  );
  late String? _assignee = widget.item.assignedTo;
  late DateTime? _due = widget.item.dueDate;
  late String? _unit = _base.unit;
  late bool _important = _base.important;
  late _RepeatKind _repeat = _kindOf(_base.repeat);

  /// Round 4: take turns (each done occurrence goes to the other person).
  late bool _turns = _base.takeTurns;
  late Set<int> _days = {
    if (_base.repeat case PlanningRepeatWeekdays(:final days)) ...days,
  };
  late PlanningReminder _reminder = _base.reminder;
  late TimeOfDay? _time = _base.reminderTime;
  late List<PlanningSubitem> _steps = [..._base.subitems];

  /// Contacts phase 3: who to call for it.
  late ContactCard? _contact = _base.contact;
  bool _askPartner = false;

  /// The due date was set to today because a repeat needs one.
  bool _dueFromRepeat = false;

  /// Set once Save is tapped with the item emptied, so its field says so.
  bool _tried = false;

  static String _quantityText(double? q) {
    if (q == null) return '';
    return q == q.roundToDouble() ? q.toInt().toString() : q.toString();
  }

  static _RepeatKind _kindOf(PlanningRepeat? r) => switch (r) {
    null => _RepeatKind.never,
    PlanningRepeatDaily() => _RepeatKind.daily,
    PlanningRepeatWeekly() => _RepeatKind.weekly,
    PlanningRepeatMonthly() => _RepeatKind.monthly,
    // A bill's longer repeats live on expense lines, never in this sheet.
    PlanningRepeatQuarterly() || PlanningRepeatYearly() => _RepeatKind.monthly,
    PlanningRepeatWeekdays() => _RepeatKind.days,
  };

  PlanningMember? get _partner =>
      widget.members.where((m) => m.id != widget.meId).firstOrNull;

  String _firstName(PlanningMember? m) =>
      planningFirstName(m?.displayName) ??
      AppLocalizations.of(context)!.planning_itemDetailsYourPartner;

  double? get _quantityValue =>
      double.tryParse(_quantity.text.trim().replaceAll(',', '.'));

  /// The typed price in minor units (null: empty or unreadable).
  int? get _priceValue => widget.currency == null ? null : parsePlanningMoney(_price.text, widget.currency!);

  bool get _priceBad =>
      widget.currency != null &&
      _price.text.trim().isNotEmpty &&
      (_priceValue == null || _priceValue! > 100000000000);

  bool get _quantityBad =>
      _quantity.text.trim().isNotEmpty &&
      (_quantityValue == null || _quantityValue! <= 0);

  @override
  void dispose() {
    _text.dispose();
    _section.dispose();
    _price.dispose();
    _quantity.dispose();
    _notes.dispose();
    _step.dispose();
    _stepFocus.dispose();
    super.dispose();
  }

  PlanningRepeat? _repeatValue() => switch (_repeat) {
    _RepeatKind.never => null,
    _RepeatKind.daily => PlanningRepeat.daily,
    _RepeatKind.weekly => PlanningRepeat.weekly,
    // An unchanged monthly rule keeps its day of the month.
    _RepeatKind.monthly =>
      _base.repeat is PlanningRepeatMonthly
          ? _base.repeat
          : PlanningRepeat.monthly(),
    _RepeatKind.days => PlanningRepeat.weekdays({..._days}),
  };

  PlanningItemDetails _details(bool on) {
    if (!on) return _base;
    final notes = _notes.text.trim();
    final timed =
        _reminder == PlanningReminder.dayOf ||
        _reminder == PlanningReminder.dayBefore;
    return PlanningItemDetails(
      notes: notes.isEmpty ? null : notes,
      quantity: _quantity.text.trim().isEmpty ? null : _quantityValue,
      unit: _unit,
      important: _important,
      subitems: _steps,
      repeat: _repeatValue(),
      // With Round 4 off, a stored rule is carried through unchanged. Turns
      // are sent only when the owner saved is a member (asking saves one:
      // planningEditOwner) and there is a partner; otherwise they end and
      // the repeat stays, so no save fails over turns (review I2).
      takeTurns:
          _repeatValue() != null &&
          _partner != null &&
          (_askPartner || widget.members.any((m) => m.id == _assignee)) &&
          (ref.read(planningWorkspaceR4OnProvider) ? _turns : _base.takeTurns),
      reminder: _reminder,
      reminderTime:
          timed ? (_time ?? const TimeOfDay(hour: 9, minute: 0)) : null,
      // Shown only for a shopping list; elsewhere the stored price is kept.
      priceMinor:
          widget.currency == null ? _base.priceMinor : (_price.text.trim().isEmpty ? null : _priceValue),
      contact: _contact,
    );
  }

  void _save() {
    // Any Save (a screen reader's too, with no touch): the words heard land
    // first.
    _text.keepDictatedWords(DictationStopReason.submitted);
    _notes.keepDictatedWords(DictationStopReason.submitted);
    final on = ref.read(planningWorkspaceOnProvider);
    final text = _text.text.trim();
    if (text.isEmpty || (on && (_quantityBad || _priceBad))) {
      setState(() => _tried = true);
      return;
    }
    final section = widget.aisles != null ? (_aisle ?? '') : _section.text.trim();
    popPlanningSheet<PlanningItemEdit>(context, (
      text: text,
      section: section.isEmpty ? null : section,
      assignedTo: _assignee,
      dueDate: _due,
      details: _details(on),
      askPartner: on && _askPartner,
    ));
  }

  /// Delete, under Notes: closes the sheet unsaved, then removes the item.
  Widget _deleteButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The app's outlined button, in the error colour.
    return AppButton(
      key: const ValueKey('item-details-delete'),
      label: AppLocalizations.of(context)!.planning_itemDetailsDelete,
      variant: ButtonVariant.outline,
      prefixIcon: Icons.delete_outline_rounded,
      prefixIconColor: scheme.error,
      outlineColor: scheme.error,
      textColor: scheme.error,
      onPressed: () {
        final delete = widget.onDelete!;
        popPlanningSheet<PlanningItemEdit>(context);
        delete();
      },
    );
  }

  void _setRepeat(_RepeatKind k) => setState(() {
    _repeat = k;
    if (k == _RepeatKind.never) _turns = false;
    if (k != _RepeatKind.never && _due == null) {
      _due = DateUtils.dateOnly(DateTime.now());
      _dueFromRepeat = true;
    }
    if (k == _RepeatKind.days && _days.isEmpty) {
      _days = {(_due ?? DateTime.now()).weekday};
    }
  });

  void _addStep() {
    final text = _step.text.trim();
    if (text.isEmpty || _steps.length >= _maxSteps) return;
    setState(() {
      _steps = [..._steps, PlanningSubitem(id: const Uuid().v4(), text: text)];
      _step.clear();
    });
    if (_steps.length < _maxSteps) _stepFocus.requestFocus();
  }

  Future<void> _pickTime() async {
    final t = _time ?? const TimeOfDay(hour: 9, minute: 0);
    final picked = await showWheelPickerSheet(
      context,
      title: AppLocalizations.of(context)!.planning_itemDetailsRemindMeAt,
      mode: WheelPickerMode.time,
      initial: DateTime(2000, 1, 1, t.hour, t.minute),
      minimum: DateTime(2000, 1, 1),
      maximum: DateTime(2000, 1, 1, 23, 59),
    );
    if (picked != null && mounted) {
      setState(() => _time = TimeOfDay.fromDateTime(picked));
    }
  }

  Widget _who(bool on) {
    final partner = _partner;
    final couple = coupleLabel(
      ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
    );
    final partnerName = _firstName(partner);
    final showAsk =
        on &&
        widget.asks &&
        partner != null &&
        !_askPartner &&
        _assignee != partner.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<String>(
          segments: [
            // One line each, cut with an ellipsis (a long couple name).
            ButtonSegment(
              value: widget.meId,
              label: _oneLine(AppLocalizations.of(context)!.planning_itemDetailsWhoMe),
            ),
            if (partner != null)
              ButtonSegment(value: partner.id, label: _oneLine(partnerName)),
            ButtonSegment(value: '', label: _oneLine(couple)),
          ],
          selected: {_assignee ?? ''},
          onSelectionChanged:
              (s) => setState(() {
                _assignee = s.first.isEmpty ? null : s.first;
                _askPartner = false;
                // The couple's segment ends taking turns (as the server does).
                if (_assignee == null) _turns = false;
              }),
        ),
        if (_askPartner)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Text(
              AppLocalizations.of(context)!.planning_itemDetailsAskedOnSave(
                partnerName,
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (showAsk)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.front_hand_outlined),
              label: Text(
                AppLocalizations.of(context)!.planning_itemDetailsAsk(partnerName),
              ),
              onPressed:
                  () => setState(() {
                    _askPartner = true;
                    _assignee = partner.id;
                  }),
            ),
          ),
      ],
    );
  }

  Widget _oneLine(String text) =>
      Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false);

  /// What each choice under "Who's on it" means, by name.
  String _whoHint(bool on) {
    final partner = _partner;
    final couple = coupleLabel(
      ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
    );
    final l = AppLocalizations.of(context)!;
    if (partner == null) {
      return l.planning_itemDetailsWhoHintSolo(couple);
    }
    final name = _firstName(partner);
    return on && widget.asks
        ? l.planning_itemDetailsWhoHintPickAsk(couple, name)
        : l.planning_itemDetailsWhoHintPick(couple);
  }

  Widget _dueRow() => InfoRowWidget(
    icon: Icons.event_rounded,
    showAvatar: false,
    iconSize: 20.h,
    iconColor: Theme.of(context).colorScheme.primary,
    title:
        _due == null
            ? AppLocalizations.of(context)!.planning_itemDetailsAddDueDate
            : AppLocalizations.of(context)!.planning_itemDetailsDue(
              formatPlanningRange(context, _due, null),
            ),
    subtitle: '',
    padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
    showDivider: false,
    showTrailingArrow: _due == null,
    trailing:
        _due == null
            ? null
            : IconButton(
              tooltip: AppLocalizations.of(context)!.planning_itemDetailsClearDueDate,
              icon: const Icon(Icons.close_rounded),
              onPressed:
                  () => setState(() {
                    _due = null;
                    _dueFromRepeat = false;
                  }),
            ),
    onTap: () async {
      final d = await pickPlanningDate(
        context,
        initial: _due,
        onChanged: (d) => setState(() => _due = d),
      );
      if (mounted) {
        setState(() {
          _due = d;
          _dueFromRepeat = false;
        });
      }
    },
  );

  /// Round 3: the price of one ("Price per kg" once a unit is chosen).
  Widget _priceField() => AppTextFormField(
    controller: _price,
    label:
        _unit == null
            ? AppLocalizations.of(context)!.planning_itemDetailsPriceEach
            : AppLocalizations.of(context)!.planning_itemDetailsPricePerUnit(
              _unit!,
            ),
    hintText: planningMoneyHint(widget.currency!),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    suffixText: widget.currency,
    errorText: _tried && _priceBad ? AppLocalizations.of(context)!.planning_itemDetailsPriceError : null,
    onChanged: (_) => setState(() {}),
  );

  /// Round 3: the aisle, chosen from the shop's aisles and the list's own.
  Widget _aisleField() {
    final choices = <String>[
      ...widget.aisles!,
      if (_aisle != null && !widget.aisles!.contains(_aisle)) _aisle!,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: GlassSelect<String>(
        value: _aisle,
        items: [for (final a in choices) (a, a)],
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.planning_itemDetailsAisle,
        ),
        onChanged: (a) => setState(() => _aisle = a),
      ),
    );
  }

  Widget _quantityAndUnit() {
    final units = <(String?, String)>[
      (null, AppLocalizations.of(context)!.planning_itemDetailsNoUnit),
      for (final u in _units) (u, u),
      if (_unit != null && !_units.contains(_unit)) (_unit, _unit!),
    ];
    // Softened, as every field label here.
    final labelColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppTextFormField(
            controller: _quantity,
            label: AppLocalizations.of(context)!.planning_itemDetailsQuantity,
            labelColor: labelColor,
            hintText: '2',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d{0,8}([.,]\d{0,2})?'),
              ),
            ],
            errorText: _tried && _quantityBad ? AppLocalizations.of(context)!.planning_itemDetailsQuantityError : null,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const Gap(Spacing.md),
        Expanded(
          // The text field look, so it lines up with Quantity.
          child: GlassSelect<String?>(
            value: _unit,
            items: units,
            fieldLabel: AppLocalizations.of(context)!.planning_itemDetailsUnit,
            labelColor: labelColor,
            onChanged: (u) => setState(() => _unit = u),
          ),
        ),
      ],
    );
  }

  /// Round 4: "Take turns" is offered for a repeating item when there is a
  /// partner to take turns with.
  bool get _showTurns =>
      ref.watch(planningWorkspaceR4OnProvider) &&
      _repeat != _RepeatKind.never &&
      _partner != null;

  void _setTurns(bool on) => setState(() {
    _turns = on;
    // Turns go between the two of you: it starts with me when it was ours.
    if (on && !widget.members.any((m) => m.id == _assignee)) {
      _assignee = widget.meId;
      _askPartner = false;
    }
  });

  /// "Take turns" with a switch, as the Important row; when on, who it goes
  /// between, its current owner first. Never a number.
  Widget _turnsRow() {
    final scheme = Theme.of(context).colorScheme;
    final partner = _firstName(_partner);
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: InkWell(
            key: const ValueKey('planning-item-take-turns'),
            onTap: () => _setTurns(!_turns),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
              child: Row(
                children: [
                  Icon(Icons.swap_horiz_rounded, color: scheme.primary),
                  const Gap(Spacing.md),
                  Expanded(child: Text(l.planning_itemDetailsTakeTurns)),
                  Switch(value: _turns, onChanged: _setTurns),
                ],
              ),
            ),
          ),
        ),
        if (_turns)
          Text(
            _assignee == widget.meId
                ? l.planning_itemDetailsTurnsYouFirst(partner)
                : l.planning_itemDetailsTurnsPartnerFirst(partner),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }

  /// A star and a switch; the whole row toggles (no ListTile in sheets).
  Widget _importantRow() => MergeSemantics(
    child: InkWell(
      key: const ValueKey('planning-item-important'),
      onTap: () => setState(() => _important = !_important),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
        child: Row(
          children: [
            Icon(
              _important ? Icons.star_rounded : Icons.star_outline_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const Gap(Spacing.md),
            Expanded(
              child: Text(AppLocalizations.of(context)!.planning_itemDetailsImportant),
            ),
            Switch(
              value: _important,
              onChanged: (v) => setState(() => _important = v),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _repeatField() {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSelect<_RepeatKind>(
          value: _repeat,
          items: [
            (_RepeatKind.never, l.planning_itemDetailsRepeatNever),
            (_RepeatKind.daily, l.planning_itemDetailsRepeatDaily),
            (_RepeatKind.weekly, l.planning_itemDetailsRepeatWeekly),
            (_RepeatKind.monthly, l.planning_itemDetailsRepeatMonthly),
            (_RepeatKind.days, l.planning_itemDetailsRepeatDays),
          ],
          decoration: InputDecoration(
            labelText: l.planning_itemDetailsRepeat,
            prefixIcon: const Icon(Icons.repeat_rounded),
          ),
          onChanged: _setRepeat,
        ),
        if (_dueFromRepeat)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Text(
              l.planning_itemDetailsStartsToday,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        if (_showTurns) ...[const Gap(Spacing.sm), _turnsRow()],
        if (_repeat == _RepeatKind.days)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.sm),
            child: Wrap(
              spacing: Spacing.xs,
              runSpacing: Spacing.xs,
              children: [
                for (var d = 1; d <= 7; d++)
                  Semantics(
                    container: true,
                    button: true,
                    label:
                        _days.contains(d)
                            ? l.planning_itemDetailsDaySelected(
                              _weekdayName(context, d),
                            )
                            : _weekdayName(context, d),
                    excludeSemantics: true,
                    child: FilterChip(
                      label: Text(_weekdayName(context, d, short: true)),
                      selected: _days.contains(d),
                      showCheckmark: false,
                      onSelected:
                          (on) => setState(() {
                            // At least one day stays chosen.
                            if (!on && _days.length == 1) return;
                            _days =
                                on ? {..._days, d} : ({..._days}..remove(d));
                          }),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _reminderField() {
    final l = AppLocalizations.of(context)!;
    final timed =
        _reminder == PlanningReminder.dayOf ||
        _reminder == PlanningReminder.dayBefore;
    final t = _time ?? const TimeOfDay(hour: 9, minute: 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSelect<PlanningReminder>(
          value: _reminder,
          items: [
            (PlanningReminder.byDefault, l.planning_itemDetailsReminderMorning),
            (PlanningReminder.dayOf, l.planning_itemDetailsReminderDayOf),
            (PlanningReminder.dayBefore, l.planning_itemDetailsReminderDayBefore),
            (PlanningReminder.none, l.planning_itemDetailsReminderNone),
          ],
          decoration: InputDecoration(
            labelText: l.planning_itemDetailsReminder,
            prefixIcon: const Icon(Icons.notifications_none_rounded),
            helperText:
                _due == null && _reminder != PlanningReminder.none
                    ? l.planning_itemDetailsReminderNeedsDue
                    : null,
          ),
          onChanged: (r) => setState(() => _reminder = r),
        ),
        if (timed) const Gap(Spacing.sm),
        if (timed)
          InfoRowWidget(
            icon: Icons.schedule_rounded,
            showAvatar: false,
            iconSize: 20.h,
            iconColor: Theme.of(context).colorScheme.primary,
            title:
                l.planning_itemDetailsRemindAt(
                  MyDateFormat.toTime(DateTime(2000, 1, 1, t.hour, t.minute)),
                ),
            subtitle: '',
            padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
            showDivider: false,
            showTrailingArrow: true,
            onTap: _pickTime,
          ),
      ],
    );
  }

  Widget _stepsField() {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, s) in _steps.indexed)
          Row(
            key: ValueKey('step-${s.id}'),
            children: [
              Checkbox(
                value: s.done,
                semanticLabel: s.text,
                onChanged:
                    (v) => setState(() {
                      _steps = [..._steps]..[i] = s.copyWith(done: v ?? false);
                    }),
              ),
              Expanded(
                child: Text(
                  s.text,
                  style:
                      s.done
                          ? TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: scheme.outline,
                          )
                          : null,
                ),
              ),
              IconButton(
                tooltip: l.planning_itemDetailsRemoveStep,
                icon: const Icon(Icons.close_rounded),
                onPressed:
                    () => setState(() => _steps = [..._steps]..removeAt(i)),
              ),
            ],
          ),
        if (_steps.length < _maxSteps)
          AppTextFormField(
            controller: _step,
            focusNode: _stepFocus,
            label: l.planning_itemDetailsNewStep,
            hintText: l.planning_itemDetailsAddStep,
            inputFormatters: [CodePointLengthFormatter(200)],
            buildCounter: codePointCounter(_step, 200),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _addStep(),
          )
        else
          Text(
            l.planning_itemDetailsStepsMax(_maxSteps),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  Widget? _footer(bool on) {
    if (!on) return null;
    final l = AppLocalizations.of(context)!;
    final item = widget.item;
    String? nameOf(String? id) => planningFirstName(
      widget.members.where((m) => m.id == id).firstOrNull?.displayName,
    );
    final lines = <String>[
      if (item.createdAt.year > 1970)
        MyDateFormat.join([
          if (nameOf(item.createdBy) case final n?)
            l.planning_itemDetailsAddedBy(n)
          else
            l.planning_itemDetailsAdded,
          MyDateFormat.toDate(item.createdAt.toLocal()),
        ]),
      if (_base.repeat != null && item.lastDone != null)
        MyDateFormat.join([
          if (nameOf(item.lastDone!.by) case final n?)
            l.planning_itemDetailsLastDoneBy(n)
          else
            l.planning_itemDetailsLastDone,
          MyDateFormat.toDate(item.lastDone!.at.toLocal()),
        ]),
    ];
    if (lines.isEmpty) return null;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final l in lines) Text(l, style: style)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final on = ref.watch(planningWorkspaceOnProvider);
    final labelColor = Theme.of(
      context,
    ).colorScheme.onSurface.withValues(alpha: 0.6);
    final footer = _footer(on);
    // A tap on any blank part of the sheet puts the keyboard away.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // No title; Save saves. Stays put while the fields scroll.
            BottomSheetHeader(title: '', actionLabel: l.planning_itemDetailsSave,
              onPressed: _save,
            ),
            Flexible(
              child: SingleChildScrollView(
                // A small gap under Save before the first card.
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.sm,
                  Spacing.lg,
                  Spacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Related fields together on flat cards, each saying
                    // how it works (owner 2026-12-06).
                    FormSectionCard(
                      icon: Icons.edit_note_rounded,
                      title: l.planning_itemDetailsCardItem,
                      hint: on
                          ? l.planning_itemDetailsCardItemHint
                          : null,
                      children: [
                        AppTextFormField(
                          controller: _text,
                          dictation: true,
                          label: l.planning_itemDetailsItemLabel,
                          hintText: l.planning_itemDetailsItemHint,
                          labelColor: labelColor,
                          errorText:
                              _tried && _text.text.trim().isEmpty
                                  ? l.planning_itemDetailsItemError
                                  : null,
                          inputFormatters: [CodePointLengthFormatter(500)],
                          buildCounter: codePointCounter(_text, 500),
                          onChanged: (_) => setState(() {}),
                        ),
                        if (on) ...[
                          _quantityAndUnit(),
                          if (widget.currency != null) _priceField(),
                          _importantRow(),
                        ],
                      ],
                    ),
                    FormSectionCard(
                      icon: Icons.view_agenda_outlined,
                      title: l.planning_itemDetailsCardWhere,
                      hint: widget.aisles != null
                          ? l.planning_itemDetailsCardWhereAisleHint
                          : l.planning_itemDetailsCardWhereSectionHint,
                      children: [
                        if (widget.aisles != null)
                          _aisleField()
                        else
                          AppTextFormField(
                            controller: _section,
                            label: l.planning_itemDetailsSectionLabel,
                            hintText: l.planning_itemDetailsSectionHint,
                            labelColor: labelColor,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [CodePointLengthFormatter(40)],
                            buildCounter: codePointCounter(_section, 40),
                          ),
                      ],
                    ),
                    FormSectionCard(
                      icon: Icons.people_outline_rounded,
                      title: l.planning_itemDetailsCardWho,
                      hint: _whoHint(on),
                      children: [_who(on)],
                    ),
                    FormSectionCard(
                      icon: Icons.event_rounded,
                      title: l.planning_itemDetailsCardWhen,
                      hint: on
                          ? l.planning_itemDetailsCardWhenHint
                          : l.planning_itemDetailsCardWhenHintBasic,
                      children: [
                        // Room between the heading row and the date, and
                        // between each choice: the labels sit on the borders.
                        const Gap(Spacing.sm),
                        // The same row the Date block picks its dates from.
                        _dueRow(),
                        if (on) ...[
                          const Gap(Spacing.lg),
                          _repeatField(),
                          const Gap(Spacing.lg),
                          _reminderField(),
                        ],
                      ],
                    ),
                    if (on) ...[
                      FormSectionCard(
                        icon: Icons.checklist_rounded,
                        title: l.planning_itemDetailsCardSteps,
                        hint: l.planning_itemDetailsCardStepsHint,
                        children: [_stepsField()],
                      ),
                      // Contacts phase 3: one contact, added from the phone
                      // or typed in; the item then shows a call button.
                      FormSectionCard(
                        icon: Icons.contact_phone_outlined,
                        title: l.planning_itemDetailsCardContact,
                        hint: l.planning_itemDetailsCardContactHint,
                        children: [
                          PlanningContactField(
                            contact: _contact,
                            onChanged: (c) => setState(() => _contact = c),
                          ),
                        ],
                      ),
                      FormSectionCard(
                        icon: Icons.sticky_note_2_outlined,
                        title: l.planning_itemDetailsCardNotes,
                        hint: l.planning_itemDetailsCardNotesHint,
                        children: [
                          AppTextFormField(
                            controller: _notes,
                            dictation: true,
                            // The card's title names it.
                            label: '',
                            hintText: l.planning_itemDetailsNotesHint,
                            minLines: 2,
                            maxLines: 6,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            inputFormatters: [CodePointLengthFormatter(2000)],
                            buildCounter: codePointCounter(_notes, 2000),
                          ),
                        ],
                      ),
                    ],
                    // Delete under Notes, above who added it (owner 2026-12-08).
                    if (widget.onDelete != null) ...[
                      const Gap(Spacing.md),
                      _deleteButton(context),
                    ],
                    if (footer != null) footer,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
