// Planning workspace Round 2: the sheet that adds or edits one of my wishes
// or one of my private gift ideas for my partner.
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/dictation/dictation_machine.dart'
    show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_money.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';

/// Adds ([wish] null) or edits one of my wishes. The sheet stays open until
/// the save works; a new wish keeps one id for the whole sheet, so a retry
/// can't add it twice.
Future<void> showWishEditor(
  BuildContext context,
  WidgetRef ref, {
  required PlanningEntryArgs args,
  required PlanningBlock block,
  PlanningItem? wish,
  required String currency,
}) {
  final ctl = ref.read(planningEntryProvider(args).notifier);
  // Read now: the save callback runs after an await.
  final l = AppLocalizations.of(context)!;
  return BottomSheetUtils.showDocumentationBottomSheet<void>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    widget: WishEditor(
      title:
          wish == null
              ? AppLocalizations.of(context)!.planning_wishEditorAddWish
              : AppLocalizations.of(context)!.planning_wishEditorEditWish,
      currency: wish?.currency ?? currency,
      name: wish?.text ?? '',
      url: wish?.url,
      amountMinor: wish?.amountMinor,
      notes: wish?.details.notes,
      mostWanted: wish?.details.important ?? false,
      showMostWanted: true,
      save: (fields, id) async {
        try {
          await ctl.saveWish(block.id, existing: wish, id: id, fields: fields);
          return null;
        } on PlanningStaleVersion {
          if (context.mounted) {
            context.showInfoSnackbar(l.planning_wishEditorChanged);
          }
          return null;
        } catch (e) {
          return planningErrorText(l, mapPlanningError(e));
        }
      },
    ),
  );
}

/// Adds ([idea] null) or edits one of my private ideas for [partner].
Future<void> showWishIdeaEditor(
  BuildContext context,
  WidgetRef ref, {
  required PlanningEntryArgs args,
  required PlanningBlock block,
  PlanningWishIdea? idea,
  required String currency,
  required String partner,
}) {
  final ctl = ref.read(planningEntryProvider(args).notifier);
  // Read now: the save callback runs after an await.
  final l = AppLocalizations.of(context)!;
  return BottomSheetUtils.showDocumentationBottomSheet<void>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    widget: WishEditor(
      title:
          idea == null
              ? AppLocalizations.of(context)!.planning_wishEditorAddIdea(partner)
              : AppLocalizations.of(context)!.planning_wishEditorEditIdea,
      currency: currency,
      name: idea?.text ?? '',
      url: idea?.url,
      amountMinor: idea?.amountMinor,
      notes: idea?.notes,
      mostWanted: false,
      showMostWanted: false,
      save: (fields, id) async {
        try {
          await ctl.saveWishIdea(
            block.id,
            existing: idea,
            id: id,
            fields: fields,
          );
          return null;
        } on PlanningStaleVersion {
          return null;
        } catch (e) {
          return planningErrorText(l, mapPlanningError(e));
        }
      },
    ),
  );
}

/// Name, link, price, notes and (wishes only) Most wanted. [save] returns
/// an error message to show, or null when saved.
class WishEditor extends StatefulWidget {
  const WishEditor({
    super.key,
    required this.title,
    required this.currency,
    required this.name,
    required this.url,
    required this.amountMinor,
    required this.notes,
    required this.mostWanted,
    required this.showMostWanted,
    required this.save,
  });

  final String title;
  final String currency;
  final String name;
  final String? url;
  final int? amountMinor;
  final String? notes;
  final bool mostWanted;
  final bool showMostWanted;
  final Future<String?> Function(Map<String, dynamic> fields, String id) save;

  @override
  State<WishEditor> createState() => _WishEditorState();
}

class _WishEditorState extends State<WishEditor> {
  late final _name = DictationTextEditingController(
    text: widget.name,
    maxCodePoints: 500,
  );
  late final _url = TextEditingController(text: widget.url ?? '');
  late final _price = TextEditingController(
    text: _initialAmount(widget.amountMinor),
  );
  late final _notes = DictationTextEditingController(
    text: widget.notes ?? '',
    maxCodePoints: 2000,
  );
  late bool _mostWanted = widget.mostWanted;
  final String _id = const Uuid().v4();
  bool _saving = false;
  bool _tried = false;
  String? _error;

  String _initialAmount(int? minor) {
    if (minor == null) return '';
    final digits = planningCurrencyDigits(widget.currency);
    if (digits == 0) return '$minor';
    final s = minor.toString().padLeft(digits + 1, '0');
    return '${s.substring(0, s.length - digits)}.${s.substring(s.length - digits)}';
  }

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? get _nameError =>
      _tried && _name.text.trim().isEmpty ? AppLocalizations.of(context)!.planning_wishEditorNameError : null;
  String? get _urlError =>
      _url.text.trim().isEmpty ? null : planningUrlError(context, _url.text);
  int? get _priceMinor => parsePlanningMoney(_price.text, widget.currency);
  String? get _priceError =>
      _price.text.trim().isNotEmpty && _priceMinor == null
          ? AppLocalizations.of(context)!.planning_wishEditorPriceError
          : null;

  Future<void> _submit() async {
    if (_saving) return;
    _name.keepDictatedWords(DictationStopReason.submitted);
    _notes.keepDictatedWords(DictationStopReason.submitted);
    if (_name.text.trim().isEmpty || _urlError != null || _priceError != null) {
      setState(() => _tried = true);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final notes = _notes.text.trim();
    final price = _priceMinor;
    final error = await widget.save(<String, dynamic>{
      'text': _name.text.trim(),
      'url': _url.text.trim().isEmpty ? null : normalizePlanningUrl(_url.text),
      // No 'currency': the price is in the plan's currency, which the
      // server stamps (the wish RPCs accept only these keys).
      'amount_minor': price,
      'notes': notes.isEmpty ? null : notes,
      if (widget.showMostWanted) 'important': _mostWanted,
    }, _id);
    if (!mounted) return;
    if (error == null) {
      popPlanningSheet(context);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final labelColor = scheme.onSurface.withValues(alpha: 0.6);
    final nameError = _nameError;
    final urlError = _tried || _url.text.isNotEmpty ? _urlError : null;
    final priceError = _priceError;
    double? height(String? error) =>
        error == null ? FormTokens.compactFieldHeight : null;
    // A tap on any blank part of the sheet puts the keyboard away.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BottomSheetHeader(
            actionLabel: l.planning_wishEditorSave,
            title: widget.title,
            onPressed: _submit,
          ),
          if (_saving) const LinearProgressIndicator(),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextFormField(
                    controller: _name,
                    dictation: true,
                    autofocus: widget.name.isEmpty,
                    textCapitalization: TextCapitalization.sentences,
                    label: l.planning_wishEditorName,
                    hintText: l.planning_wishEditorNameHint,
                    labelColor: labelColor,
                    height: height(nameError),
                    errorText: nameError,
                    inputFormatters: [CodePointLengthFormatter(500)],
                    onChanged: (_) => setState(() {}),
                  ),
                  const Gap(Spacing.sm),
                  AppTextFormField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    enableSuggestions: false,
                    label: l.planning_wishEditorLink,
                    hintText: l.planning_wishEditorLinkHint,
                    labelColor: labelColor,
                    height: height(urlError),
                    errorText: urlError,
                    inputFormatters: [CodePointLengthFormatter(2048)],
                    onChanged: (_) => setState(() {}),
                  ),
                  const Gap(Spacing.sm),
                  AppTextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    label: l.planning_wishEditorPrice,
                    hintText: planningMoneyHint(widget.currency),
                    suffixText: widget.currency,
                    labelColor: labelColor,
                    height: height(priceError),
                    errorText: priceError,
                    onChanged: (_) => setState(() {}),
                  ),
                  const Gap(Spacing.sm),
                  AppTextFormField(
                    controller: _notes,
                    dictation: true,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.newline,
                    keyboardType: TextInputType.multiline,
                    minLines: 2,
                    maxLines: 6,
                    label: l.planning_wishEditorNotes,
                    hintText: l.planning_wishEditorNotesHint,
                    labelColor: labelColor,
                    inputFormatters: [CodePointLengthFormatter(2000)],
                  ),
                  if (widget.showMostWanted) ...[
                    const Gap(Spacing.sm),
                    MergeSemantics(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.planning_wishEditorMostWanted,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                            Switch.adaptive(
                              value: _mostWanted,
                              onChanged:
                                  (v) => setState(() => _mostWanted = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: Spacing.sm),
                      child: Text(
                        _error!,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  const Gap(Spacing.md),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
