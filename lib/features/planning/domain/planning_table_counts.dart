/// Round 6 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
/// a table's answer counts ("Coming 82"), and filtering its rows on this
/// device. Pure; nothing here is saved.
library;

import 'package:attune/core/contacts/contact_card.dart';

import '../data/planning_models.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// One count chip. [value] is the choice it filters to (null: "No answer");
/// a check column's count has [isCheck] and no value.
class PlanningTableCount {
  const PlanningTableCount({
    required this.columnKey,
    required this.label,
    required this.count,
    this.value,
    this.isCheck = false,
  });

  final String columnKey;
  final String label;
  final int count;
  final String? value;
  final bool isCheck;

  /// A blank or no-longer-offered answer.
  bool get isNoAnswer => !isCheck && value == null;
}

/// Per choice column, each option in order with how many rows chose it,
/// then "No answer" (blank or a removed option) when there are any; per
/// check column, the ticked rows. Always over all [rows].
List<PlanningTableCount> planningTableCounts(
  AppLocalizations l,
  List<PlanningTableColumn> cols,
  List<PlanningItem> rows,
) {
  final out = <PlanningTableCount>[];
  for (final c in cols) {
    if (c.type == PlanningColumnType.choice) {
      final counts = {for (final o in c.options) o: 0};
      var none = 0;
      for (final r in rows) {
        final v = r.cells[c.key];
        if (v is String && counts.containsKey(v)) {
          counts[v] = counts[v]! + 1;
        } else {
          none++;
        }
      }
      for (final o in c.options) {
        out.add(
          PlanningTableCount(
            columnKey: c.key,
            label: o,
            count: counts[o]!,
            value: o,
          ),
        );
      }
      if (none > 0) {
        out.add(
          PlanningTableCount(
            columnKey: c.key,
            label: l.planning_tableNoAnswer,
            count: none,
          ),
        );
      }
    } else if (c.type == PlanningColumnType.check) {
      out.add(
        PlanningTableCount(
          columnKey: c.key,
          label: c.label,
          count: rows.where((r) => r.cells[c.key] == true).length,
          isCheck: true,
        ),
      );
    }
  }
  return out;
}

/// [rows] that match every filter given: [query] in any text cell or a
/// contact's name or role (case and accents ignored), the [choice] (a null value: no answer, given
/// [choiceOptions] for that column), and ticked in [checkKey].
List<PlanningItem> planningTableFilter(
  List<PlanningItem> rows, {
  String? query,
  ({String columnKey, String? value})? choice,
  List<String> choiceOptions = const [],
  String? checkKey,
  List<String> textKeys = const [],
}) {
  final q = planningFoldText(query?.trim() ?? '');
  return [
    for (final r in rows)
      if ((q.isEmpty || _matches(r, q, textKeys)) &&
          (choice == null ||
              _chose(r.cells[choice.columnKey], choice.value, choiceOptions)) &&
          (checkKey == null || r.cells[checkKey] == true))
        r,
  ];
}

bool _chose(Object? cell, String? value, List<String> options) =>
    value == null ? !(cell is String && options.contains(cell)) : cell == value;

bool _matches(PlanningItem r, String q, List<String> textKeys) {
  final keys = textKeys.isEmpty ? r.cells.keys : textKeys;
  for (final k in keys) {
    final v = r.cells[k];
    if (v is String && planningFoldText(v).contains(q)) return true;
    // Contacts phase 3: a contact cell by its name and role, never a
    // number or an address.
    if (v is Map) {
      final card = ContactCard.tryParse(v);
      if (card != null &&
          planningFoldText('${card.name} ${card.role ?? ''}').contains(q)) {
        return true;
      }
    }
  }
  return planningFoldText(r.text).contains(q);
}

const _fold = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ā': 'a',
  'ă': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ē': 'e',
  'ɛ': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ī': 'i',
  'ñ': 'n',
  'ŋ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ō': 'o',
  'ø': 'o',
  'ɔ': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ū': 'u',
  'ý': 'y',
  'ÿ': 'y',
};

/// [s] lower-cased with common Latin accents (and Twi ɛ / ɔ) taken off, for
/// search: "Āma" finds "ama".
String planningFoldText(String s) {
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (final ch in lower.split('')) {
    b.write(_fold[ch] ?? ch);
  }
  return b.toString();
}
