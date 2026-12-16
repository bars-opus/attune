import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/conflict_toolkit/data/toolkit_texts.dart';
import 'package:attune/features/conflict_toolkit/presentation/toolkit_overflow.dart';

/// Spec 8 (B3 (c)): four fields in the person's own words, assembled into
/// the composer. Never a request for forgiveness; the recipient has nothing
/// to accept.
Future<String?> showApologySheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: const ApologySheet(),
          ),
    );

class ApologySheet extends StatefulWidget {
  const ApologySheet({super.key});

  @override
  State<ApologySheet> createState() => _ApologySheetState();
}

class _ApologySheetState extends State<ApologySheet> {
  final _did = TextEditingController();
  final _cost = TextEditingController();
  final _repair = TextEditingController();
  final _different = TextEditingController();

  @override
  void dispose() {
    for (final c in [_did, _cost, _repair, _different]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _text => assembleApology(
    AppLocalizations.of(context)!,
    did: _did.text,
    cost: _cost.text,
    repair: _repair.text,
    different: _different.text,
  );

  bool get _asksForgiveness => [
    _did,
    _cost,
    _repair,
    _different,
  ].any((c) => c.text.toLowerCase().contains('forgiv'));

  Widget _field(
    TextEditingController c,
    String key,
    String label,
    String prefix, {
    String? helper,
  }) => Padding(
    padding: EdgeInsets.only(top: Spacing.sm.h),
    child: AppTextFormField(
      key: Key(key),
      controller: c,
      onChanged: (_) => setState(() {}),
      label: label,
      semanticsLabel: label,
      prefixText: prefix,
      helperText: helper,
      helperMaxLines: 2,
      fitContent: true,
      textInputAction: TextInputAction.done,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final preview = _text;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToolkitSheetTitle(title: AppLocalizations.of(context)!.toolkit_hm_apologise),
            _field(_did, 'apology-did', AppLocalizations.of(context)!.toolkit_apology_whatDid, AppLocalizations.of(context)!.toolkit_apology_didPrefix),
            _field(_cost, 'apology-cost', AppLocalizations.of(context)!.toolkit_apology_whatCost, AppLocalizations.of(context)!.toolkit_apology_costPrefix),
            _field(
              _repair,
              'apology-repair',
              AppLocalizations.of(context)!.toolkit_apology_whatRepair,
              AppLocalizations.of(context)!.toolkit_apology_repairPrefix,
            ),
            _field(
              _different,
              'apology-different',
              AppLocalizations.of(context)!.toolkit_apology_whatDifferent,
              AppLocalizations.of(context)!.toolkit_apology_differentPrefix,
            ),
            Gap(Spacing.sm.h),
            Text(
              apologyLine(AppLocalizations.of(context)!),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (_asksForgiveness) ...[
              Gap(Spacing.xs.h),
              Text(
                noForgivenessNote(AppLocalizations.of(context)!),
                style: text.bodySmall,
              ),
            ],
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
    );
  }
}
