/// The optional details of a Planning item (Round 1): notes, quantity,
/// sub-items, repeat, reminder, and (Contacts phase 3) who to call. Pure value types plus the wire diff the
/// server's update_planning_block_item takes as `p_details`.
library;

import 'package:attune/core/contacts/contact_card.dart';
import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/material.dart' show TimeOfDay;

class PlanningSubitem {
  const PlanningSubitem({
    required this.id,
    required this.text,
    this.done = false,
  });

  final String id;
  final String text;
  final bool done;

  factory PlanningSubitem.fromJson(Map<String, dynamic> j) => PlanningSubitem(
    id: j['id'] as String,
    text: (j['text'] as String?) ?? '',
    done: (j['done'] as bool?) ?? false,
  );

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done};

  PlanningSubitem copyWith({String? text, bool? done}) =>
      PlanningSubitem(id: id, text: text ?? this.text, done: done ?? this.done);

  @override
  bool operator ==(Object other) =>
      other is PlanningSubitem &&
      other.id == id &&
      other.text == text &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, text, done);
}

/// How an item repeats. Wire: `{"freq": "daily"|"weekly"|"monthly"|"weekdays",
/// "days": [ISO 1..7] (weekdays only), "anchor_day": n (monthly, set by the server)}`.
sealed class PlanningRepeat {
  const PlanningRepeat();

  static const daily = PlanningRepeatDaily();
  static const weekly = PlanningRepeatWeekly();

  /// [anchorDay] is set by the server; leave it out when choosing monthly.
  static PlanningRepeat monthly({int? anchorDay}) =>
      PlanningRepeatMonthly(anchorDay);

  static PlanningRepeat weekdays(Set<int> days) => PlanningRepeatWeekdays(days);

  Map<String, dynamic> toJson();

  /// Null for no rule or a rule from a newer server.
  static PlanningRepeat? fromJson(Object? j) {
    if (j is! Map) return null;
    return switch (j['freq']) {
      'daily' => daily,
      'weekly' => weekly,
      'monthly' => PlanningRepeatMonthly((j['anchor_day'] as num?)?.toInt()),
      // Bills v2 (2026-12-08): expense lines only.
      'quarterly' => PlanningRepeatQuarterly((j['anchor_day'] as num?)?.toInt()),
      'yearly' => PlanningRepeatYearly((j['anchor_day'] as num?)?.toInt()),
      'weekdays' => PlanningRepeatWeekdays({
        for (final d in (j['days'] as List? ?? const [])) (d as num).toInt(),
      }),
      _ => null,
    };
  }
}

class PlanningRepeatDaily extends PlanningRepeat {
  const PlanningRepeatDaily();

  @override
  Map<String, dynamic> toJson() => {'freq': 'daily'};

  @override
  bool operator ==(Object other) => other is PlanningRepeatDaily;

  @override
  int get hashCode => 1;
}

class PlanningRepeatWeekly extends PlanningRepeat {
  const PlanningRepeatWeekly();

  @override
  Map<String, dynamic> toJson() => {'freq': 'weekly'};

  @override
  bool operator ==(Object other) => other is PlanningRepeatWeekly;

  @override
  int get hashCode => 2;
}

class PlanningRepeatMonthly extends PlanningRepeat {
  const PlanningRepeatMonthly([this.anchorDay]);

  final int? anchorDay;

  @override
  Map<String, dynamic> toJson() => {
    'freq': 'monthly',
    if (anchorDay != null) 'anchor_day': anchorDay,
  };

  /// The anchor is the server's bookkeeping, so it is not part of equality:
  /// an unchanged monthly rule never shows up in a diff.
  @override
  bool operator ==(Object other) => other is PlanningRepeatMonthly;

  @override
  int get hashCode => 3;
}

/// Every 3 months, on the anchor day (Bills v2: expense lines only).
class PlanningRepeatQuarterly extends PlanningRepeat {
  const PlanningRepeatQuarterly([this.anchorDay]);

  final int? anchorDay;

  @override
  Map<String, dynamic> toJson() => {
    'freq': 'quarterly',
    if (anchorDay != null) 'anchor_day': anchorDay,
  };

  @override
  bool operator ==(Object other) => other is PlanningRepeatQuarterly;

  @override
  int get hashCode => 5;
}

/// Every year, on the anchor day (Bills v2: expense lines only).
class PlanningRepeatYearly extends PlanningRepeat {
  const PlanningRepeatYearly([this.anchorDay]);

  final int? anchorDay;

  @override
  Map<String, dynamic> toJson() => {
    'freq': 'yearly',
    if (anchorDay != null) 'anchor_day': anchorDay,
  };

  @override
  bool operator ==(Object other) => other is PlanningRepeatYearly;

  @override
  int get hashCode => 6;
}

class PlanningRepeatWeekdays extends PlanningRepeat {
  const PlanningRepeatWeekdays(this.days);

  /// ISO weekdays, 1 = Monday .. 7 = Sunday.
  final Set<int> days;

  @override
  Map<String, dynamic> toJson() => {
    'freq': 'weekdays',
    'days': (days.toList()..sort()),
  };

  @override
  bool operator ==(Object other) =>
      other is PlanningRepeatWeekdays && setEquals(other.days, days);

  @override
  int get hashCode => Object.hashAll((days.toList()..sort()));
}

enum PlanningReminder {
  byDefault('default'),
  none('none'),
  dayOf('day_of'),
  dayBefore('day_before');

  const PlanningReminder(this.wire);
  final String wire;

  static PlanningReminder fromWire(Object? v) =>
      values.firstWhere((r) => r.wire == v, orElse: () => byDefault);
}

TimeOfDay? _parseTime(Object? v) {
  if (v is! String) return null;
  final p = v.split(':');
  if (p.length < 2) return null;
  final h = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  if (h == null || m == null) return null;
  return TimeOfDay(hour: h, minute: m);
}

String _hhmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class PlanningItemDetails {
  const PlanningItemDetails({
    this.notes,
    this.quantity,
    this.unit,
    this.important = false,
    this.subitems = const [],
    this.repeat,
    this.reminder = PlanningReminder.byDefault,
    this.reminderTime,
    this.priceMinor,
    this.takeTurns = false,
    this.contact,
  }) : assert(!takeTurns || repeat != null, 'take turns needs a repeat');

  final String? notes;
  final double? quantity;
  final String? unit;
  final bool important;
  final List<PlanningSubitem> subitems;
  final PlanningRepeat? repeat;
  final PlanningReminder reminder;
  final TimeOfDay? reminderTime;

  /// Round 3: the price of one (per unit), in minor units. Stored in the
  /// item's amount_minor; sent as `price_minor`.
  final int? priceMinor;

  /// Round 4: "Take turns". Each done occurrence goes to the other person
  /// (the server swaps the assignee). Wire: `repeat_rule.turns`, sent
  /// inside `repeat`; only ever true with a [repeat].
  final bool takeTurns;

  /// Contacts phase 3: who to call for it (a checklist item's one contact).
  /// Wire: the item's `contact`; sent as `contact` (null takes it off).
  final ContactCard? contact;

  /// Reads the details out of an item's JSON; every key may be missing.
  factory PlanningItemDetails.fromJson(Map<String, dynamic> j) {
    final repeat = PlanningRepeat.fromJson(j['repeat_rule']);
    return PlanningItemDetails(
        notes: j['notes'] as String?,
        quantity: (j['quantity'] as num?)?.toDouble(),
        unit: j['unit'] as String?,
        important: (j['important'] as bool?) ?? false,
        subitems: [
          for (final s in (j['subitems'] as List? ?? const []))
            PlanningSubitem.fromJson(Map<String, dynamic>.from(s as Map)),
        ],
        repeat: repeat,
        reminder: PlanningReminder.fromWire(j['reminder']),
        reminderTime: _parseTime(j['reminder_time']),
        priceMinor: (j['amount_minor'] as num?)?.toInt(),
        takeTurns:
            repeat != null && (j['repeat_rule'] as Map?)?['turns'] == true,
        contact: ContactCard.tryParse(j['contact']),
      );
  }

  PlanningItemDetails copyWith({
    String? notes,
    bool clearNotes = false,
    double? quantity,
    bool clearQuantity = false,
    String? unit,
    bool clearUnit = false,
    bool? important,
    List<PlanningSubitem>? subitems,
    PlanningRepeat? repeat,
    bool clearRepeat = false,
    PlanningReminder? reminder,
    TimeOfDay? reminderTime,
    bool clearReminderTime = false,
    int? priceMinor,
    bool clearPriceMinor = false,
    bool? takeTurns,
    ContactCard? contact,
    bool clearContact = false,
  }) => PlanningItemDetails(
    notes: clearNotes ? null : (notes ?? this.notes),
    quantity: clearQuantity ? null : (quantity ?? this.quantity),
    unit: clearUnit ? null : (unit ?? this.unit),
    important: important ?? this.important,
    subitems: subitems ?? this.subitems,
    repeat: clearRepeat ? null : (repeat ?? this.repeat),
    reminder: reminder ?? this.reminder,
    reminderTime:
        clearReminderTime ? null : (reminderTime ?? this.reminderTime),
    priceMinor: clearPriceMinor ? null : (priceMinor ?? this.priceMinor),
    takeTurns:
        !clearRepeat &&
        (repeat ?? this.repeat) != null &&
        (takeTurns ?? this.takeTurns),
    contact: clearContact ? null : (contact ?? this.contact),
  );

  /// These details with a [diffJson] patch applied (absent keys kept): how
  /// an edit still queued offline shows on the row.
  PlanningItemDetails withPatch(Map<String, dynamic> patch) {
    final j = <String, dynamic>{
      'notes': notes,
      'quantity': quantity,
      'unit': unit,
      'important': important,
      'subitems': [for (final s in subitems) s.toJson()],
      'repeat_rule':
          repeat == null
              ? null
              : {...repeat!.toJson(), if (takeTurns) 'turns': true},
      'reminder': reminder.wire,
      'reminder_time': reminderTime == null ? null : _hhmm(reminderTime!),
      'amount_minor': priceMinor,
      'contact': contact?.toJson(),
    };
    for (final e in patch.entries) {
      j[switch (e.key) {
            'repeat' => 'repeat_rule',
            'price_minor' => 'amount_minor',
            _ => e.key,
          }] =
          e.value;
    }
    return PlanningItemDetails.fromJson(j);
  }

  /// The `p_details` for a save: only the keys that differ from [base]
  /// (absent = keep). A cleared value is null; the default reminder is null too.
  Map<String, dynamic> diffJson(PlanningItemDetails base) => {
    if (notes != base.notes) 'notes': notes,
    if (quantity != base.quantity) 'quantity': quantity,
    if (unit != base.unit) 'unit': unit,
    if (important != base.important) 'important': important,
    if (!listEquals(subitems, base.subitems))
      'subitems': [for (final s in subitems) s.toJson()],
    if (repeat != base.repeat || takeTurns != base.takeTurns)
      'repeat':
          repeat == null
              ? null
              : {...repeat!.toJson(), if (takeTurns) 'turns': true},
    if (reminder != base.reminder)
      'reminder': reminder == PlanningReminder.byDefault ? null : reminder.wire,
    if (reminderTime != base.reminderTime)
      'reminder_time': reminderTime == null ? null : _hhmm(reminderTime!),
    if (priceMinor != base.priceMinor) 'price_minor': priceMinor,
    if (contact != base.contact) 'contact': contact?.normalized().toJson(),
  };
}
