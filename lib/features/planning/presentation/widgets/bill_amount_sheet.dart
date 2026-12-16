// Home & bills v2 (plan docs/superpowers/plans/2026-12-08-home-bills.md):
// "How much this time?" when paying a repeating bill, and the amount (and
// who paid) for a prepaid top-up. Pre-filled with the last amount.
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_money.dart';
import '../planning_ui.dart';

/// What the sheet gives back: this time's amount, and who paid (only when
/// [showPlanningBillAmountSheet] was given members; null otherwise).
typedef PlanningBillAmount = ({int minor, String? paidBy});

/// The amount sheet. [title] is "How much this time?" for a bill, "Top up"
/// for a top-up. [lastMinor] pre-fills the field in [currency] (fixed: the
/// line's). With [members], a "Paid by" pick starts at [paidBy]. Null when
/// dismissed: nothing is paid.
Future<PlanningBillAmount?> showPlanningBillAmountSheet(
  BuildContext context, {
  required String title,
  required int? lastMinor,
  required String currency,
  List<PlanningMember>? members,
  String? paidBy,
}) => BottomSheetUtils.showDocumentationBottomSheet<PlanningBillAmount>(
  context: context,
  // Neutral, so the field stands out against it (as Set budget).
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: _BillAmountSheet(
    title: title,
    lastMinor: lastMinor,
    currency: currency,
    members: members,
    paidBy: paidBy,
  ),
);

class _BillAmountSheet extends StatefulWidget {
  const _BillAmountSheet({
    required this.title,
    required this.lastMinor,
    required this.currency,
    this.members,
    this.paidBy,
  });

  final String title;
  final int? lastMinor;
  final String currency;
  final List<PlanningMember>? members;
  final String? paidBy;

  @override
  State<_BillAmountSheet> createState() => _BillAmountSheetState();
}

class _BillAmountSheetState extends State<_BillAmountSheet> {
  late final _c = TextEditingController(text: _initial(widget.lastMinor));
  late String? _paidBy = widget.paidBy;

  /// Set once Save is tapped with nothing usable, so the field says why.
  bool _tried = false;

  /// The last amount as typed text, in the currency's decimals ("300.00").
  String _initial(int? minor) {
    if (minor == null) return '';
    final digits = planningCurrencyDigits(widget.currency);
    if (digits == 0) return '$minor';
    final s = minor.toString().padLeft(digits + 1, '0');
    return '${s.substring(0, s.length - digits)}.${s.substring(s.length - digits)}';
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    final parsed = parsePlanningMoney(_c.text, widget.currency);
    if (parsed == null) {
      setState(() => _tried = true);
      return;
    }
    popPlanningSheet<PlanningBillAmount>(context, (
      minor: parsed,
      paidBy: widget.members == null ? null : _paidBy,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final parsed = parsePlanningMoney(_c.text, widget.currency);
    final error =
        (_c.text.isNotEmpty || _tried) && parsed == null
            ? l.planning_billAmountError
            : null;
    final members = widget.members;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(
          title: widget.title,
          actionLabel: l.commonSave,
          onPressed: _save,
        ),
        AppTextFormField(
          controller: _c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          label: l.planning_billAmountLabel,
          hintText: planningMoneyHint(widget.currency, 250),
          labelColor: scheme.onSurface.withValues(alpha: 0.6),
          height: error == null ? kMinInteractiveDimension : null,
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: Spacing.md),
            child: Center(
              widthFactor: 1,
              child: Text(
                widget.currency,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
          errorText: error,
          onChanged: (_) => setState(() {}),
          onFieldSubmitted: (_) => _save(),
        ),
        if (members != null && members.isNotEmpty) ...[
          const Gap(Spacing.md),
          GlassSelect<String?>(
            key: const ValueKey('bill-amount-paid-by'),
            value: _paidBy,
            decoration: InputDecoration(labelText: l.planning_billAmountPaidBy),
            items: [for (final m in members) (m.id, m.displayName)],
            onChanged: (v) => setState(() => _paidBy = v),
          ),
        ],
      ],
    );
  }
}
