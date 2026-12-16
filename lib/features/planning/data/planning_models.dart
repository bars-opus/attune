/// Planning models. Plain immutable classes with fromJson, matching
/// the app's model style. JSON shapes: migrations 20261012200200..0400.
library;

import 'package:attune/core/contacts/contact_card.dart';

import '../domain/planning_item_details.dart';

enum PlanningBlockType {
  text, checklist, date, table, photo, link, place, expenses, budget,
  datePoll, countdown, progress, dualClock, wishlist, pickList, contacts, unsupported
}

PlanningBlockType planningBlockTypeFromWire(String wire) => switch (wire) {
      'text' => PlanningBlockType.text,
      'checklist' => PlanningBlockType.checklist,
      'date' => PlanningBlockType.date,
      'table' => PlanningBlockType.table,
      'photo' => PlanningBlockType.photo,
      'link' => PlanningBlockType.link,
      'place' => PlanningBlockType.place,
      'expenses' => PlanningBlockType.expenses,
      'budget' => PlanningBlockType.budget,
      'date_poll' => PlanningBlockType.datePoll,
      'countdown' => PlanningBlockType.countdown,
      'progress' => PlanningBlockType.progress,
      'dual_clock' => PlanningBlockType.dualClock,
      'wishlist' => PlanningBlockType.wishlist,
      'pick_list' => PlanningBlockType.pickList,
      'contacts' => PlanningBlockType.contacts,
      _ => PlanningBlockType.unsupported,
    };

String planningBlockTypeToWire(PlanningBlockType type) => switch (type) {
      PlanningBlockType.unsupported => throw ArgumentError('unsupported has no wire form'),
      PlanningBlockType.datePoll => 'date_poll',
      PlanningBlockType.dualClock => 'dual_clock',
      PlanningBlockType.pickList => 'pick_list',
      _ => type.name,
    };

/// A table column's value type; cells are validated per type by the server.
/// [person]: one of the couple, by member id. [choice] (Round 6): one of
/// the column's [PlanningTableColumn.options]. [contact] (Contacts phase 3):
/// a contact card (public.contact_card_ok), shown by name.
enum PlanningColumnType { text, number, money, date, check, person, choice, contact }

class PlanningTableColumn {
  const PlanningTableColumn({
    required this.key,
    required this.label,
    required this.type,
    this.hint,
    this.options = const [],
  });

  final String key;
  final String label;
  final PlanningColumnType type;

  /// A short example for the column's empty field ("Shop or website"), set
  /// by templates; null for most columns.
  final String? hint;

  /// A choice column's answers, in order (1..12); empty for other types.
  final List<String> options;

  factory PlanningTableColumn.fromJson(Map<String, dynamic> j) => PlanningTableColumn(
        key: j['key'] as String,
        label: (j['label'] as String?) ?? '',
        type: PlanningColumnType.values.firstWhere((t) => t.name == j['type'], orElse: () => PlanningColumnType.text),
        hint: j['hint'] as String?,
        options: [for (final o in (j['options'] as List? ?? const [])) o as String],
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'type': type.name,
        if (hint != null) 'hint': hint,
        if (type == PlanningColumnType.choice) 'options': options,
      };
}

/// Written only by the planning-link-preview function.
class PlanningLinkPreview {
  const PlanningLinkPreview({required this.status, this.title, this.description, this.host, this.imagePath});

  final String status;
  final String? title;
  final String? description;
  final String? host;
  final String? imagePath;

  bool get isOk => status == 'ok';

  factory PlanningLinkPreview.fromJson(Map<String, dynamic> j) => PlanningLinkPreview(
        status: (j['status'] as String?) ?? 'failed',
        title: j['title'] as String?,
        description: j['description'] as String?,
        host: j['host'] as String?,
        imagePath: j['image_path'] as String?,
      );
}

class PlanningPlace {
  const PlanningPlace({required this.name, this.address, this.lat, this.lng});

  final String name;
  final String? address;
  final double? lat;
  final double? lng;

  /// False when Mapbox was unreachable and the name was typed by hand.
  bool get hasCoordinates => lat != null && lng != null;

  Map<String, dynamic> toJson() => {
        'name': name,
        if (address != null && address!.isNotEmpty) 'address': address,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      };
}

/// What a Budget counts: every Expenses line in the plan, one Expenses
/// block, a table's money columns, or a Wishlist (only the viewer's own
/// gifts and ideas, worked out by the server per person).
/// Round 3: [groceries] counts a shopping list's Estimated total (its open
/// items' price × quantity).
enum PlanningBudgetSource { all, expenses, table, wishlist, groceries }

/// What a Budget block has spent, computed by the server from what it
/// counts: in the budget's currency, plus any other currencies. [source] and
/// [sourceBlockId] are what it really counted (a deleted or foreign link
/// counts as [PlanningBudgetSource.all]).
class PlanningBudgetComputed {
  const PlanningBudgetComputed({
    required this.spentMinor,
    required this.otherCurrencies,
    this.source = PlanningBudgetSource.all,
    this.sourceBlockId,
  });

  final int spentMinor;
  final List<(String, int)> otherCurrencies;
  final PlanningBudgetSource source;
  final String? sourceBlockId;

  factory PlanningBudgetComputed.fromJson(Map<String, dynamic> j) => PlanningBudgetComputed(
        spentMinor: (j['spent_minor'] as num?)?.toInt() ?? 0,
        otherCurrencies: [
          for (final o in (j['other_currencies'] as List? ?? const []))
            ((o as Map)['currency'] as String, (o['minor'] as num).toInt())
        ],
        source: switch (j['source']) {
          'expenses' => PlanningBudgetSource.expenses,
          'table' => PlanningBudgetSource.table,
          'wishlist' => PlanningBudgetSource.wishlist,
          'groceries' => PlanningBudgetSource.groceries,
          _ => PlanningBudgetSource.all,
        },
        sourceBlockId: j['source_block_id'] as String?,
      );
}

/// "To even out" inside one plan with split on. Never summed across plans.
class PlanningBalance {
  const PlanningBalance({required this.currency, required this.minor, required this.owedTo, required this.owedBy});

  final String currency;
  final int minor;
  final String owedTo;
  final String owedBy;

  factory PlanningBalance.fromJson(Map<String, dynamic> j) => PlanningBalance(
        currency: j['currency'] as String,
        minor: (j['minor'] as num).toInt(),
        owedTo: j['owed_to'] as String,
        owedBy: j['owed_by'] as String,
      );
}

/// A Progress block's state, computed by the server: numeric (contributions
/// toward a target, counted or in money) or following a checklist.
class PlanningProgress {
  const PlanningProgress({
    required this.mode,
    required this.unit,
    required this.current,
    required this.target,
    required this.done,
    required this.total,
    required this.currency,
    this.checklistBlockId,
    this.dateBlockId,
    this.targetDate,
    this.startedOn,
    this.weekStart,
    this.markedDays = const [],
    this.checkinOn = false,
    this.checkins = const [],
    this.myCheckinThisWeek,
    this.itemsMore = false,
  });

  final String mode;

  /// A habit (Round 5): the Monday of the reader's week and the days
  /// counted in it. Its times a week is [target]; [current] is this week.
  final DateTime? weekStart;
  final List<DateTime> markedDays;

  /// The weekly "How's it going?" check-in is on (payload.checkin), the
  /// goal's story (newest first, both of you) and my check-in this week.
  final bool checkinOn;
  final List<PlanningGoalCheckin> checkins;
  final String? myCheckinThisWeek;

  /// More contributions than the newest 60 the plan read embeds.
  final bool itemsMore;

  /// The Date block it's due by, that date, and when its plan began: what
  /// its pace is worked out from. Null while there's no date.
  final String? dateBlockId;
  final DateTime? targetDate;
  final DateTime? startedOn;

  /// In checklist mode, the checklist it tracks (null while there is none).
  final String? checklistBlockId;
  final String unit;
  final int current;
  final int? target;
  final int done;
  final int total;
  final String? currency;

  bool get isChecklist => mode == 'checklist';
  bool get isHabit => mode == 'habit';
  bool get isMoney => !isChecklist && !isHabit && unit == 'money';

  /// A habit's times a week.
  int? get perWeek => isHabit ? target : null;

  /// A habit has counted this week's times (never "complete": it resets).
  bool get weekDone => isHabit && (target ?? 0) > 0 && current >= target!;

  double get fraction {
    if (isChecklist) return total == 0 ? 0 : done / total;
    final t = target ?? 0;
    return t <= 0 ? 0 : (current / t).clamp(0, 1).toDouble();
  }

  bool get isComplete => isHabit
      ? false
      : isChecklist
          ? total > 0 && done == total
          : (target ?? 0) > 0 && current >= target!;
}

/// How a week of a goal felt, in a check-in (Round 5).
enum PlanningFeeling { great, good, okay, hard }

PlanningFeeling? planningFeelingFromWire(Object? v) => switch (v) {
      'great' => PlanningFeeling.great,
      'good' => PlanningFeeling.good,
      'okay' => PlanningFeeling.okay,
      'hard' => PlanningFeeling.hard,
      _ => null,
    };

/// One person's weekly "How's it going?" line on a goal (Round 5): part of
/// the goal's story. Never counted.
class PlanningGoalCheckin {
  const PlanningGoalCheckin({
    required this.id,
    required this.userId,
    required this.weekStart,
    required this.line,
    required this.feeling,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final DateTime weekStart;
  final String line;
  final PlanningFeeling feeling;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory PlanningGoalCheckin.fromJson(Map<String, dynamic> j) => PlanningGoalCheckin(
        id: j['id'] as String,
        userId: j['user_id'] as String,
        weekStart: DateTime.parse(j['week_start'] as String),
        line: j['line'] as String,
        feeling: planningFeelingFromWire(j['feeling']) ?? PlanningFeeling.okay,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );
}

/// A category idea from the server's gallery (spec §4.1).
class PlanningGalleryTemplate {
  const PlanningGalleryTemplate({
    required this.key,
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
    required this.blockTypes,
    this.suggested = false,
  });

  final String key;
  final String name;
  final String icon;
  final String color;
  final String description;
  final List<PlanningBlockType> blockTypes;

  /// Fits the couple's About us; the server lists these first.
  final bool suggested;

  factory PlanningGalleryTemplate.fromJson(Map<String, dynamic> j) => PlanningGalleryTemplate(
        key: j['key'] as String,
        name: j['name'] as String,
        icon: j['icon'] as String,
        color: j['color'] as String,
        description: (j['description'] as String?) ?? '',
        blockTypes: [for (final t in (j['block_types'] as List? ?? const [])) planningBlockTypeFromWire(t as String)],
        suggested: j['suggested'] == true,
      );
}

class PlanningSplit {
  const PlanningSplit({required this.settledAt, required this.balances});

  final DateTime? settledAt;
  final List<PlanningBalance> balances;

  bool get isEven => balances.isEmpty;

  factory PlanningSplit.fromJson(Map<String, dynamic> j) => PlanningSplit(
        settledAt: _ts(j['settled_at']),
        balances: [
          for (final b in (j['balances'] as List? ?? const []))
            PlanningBalance.fromJson(Map<String, dynamic>.from(b as Map))
        ],
      );
}

String planningYmd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);
DateTime? _ts(Object? v) => v == null ? null : DateTime.parse(v as String);

class PlanningCategory {
  const PlanningCategory({
    required this.id,
    required this.seedKey,
    required this.name,
    required this.icon,
    required this.color,
    required this.sortKey,
    required this.hidden,
    required this.templateEntryId,
    required this.entryCount,
    required this.hasNew,
    this.templateKey,
    bool? deletable,
  }) : _deletable = deletable;

  final String id;
  final String? seedKey;
  final String name;
  final String icon;
  final String color;
  final String sortKey;
  final bool hidden;
  final String? templateEntryId;
  final int entryCount;
  final bool hasNew;

  /// The template it was made from: a starter's seed key, or the gallery key
  /// of a category made from the gallery. Picks the New plan question.
  final String? templateKey;

  bool get isStarter => seedKey != null;

  /// From the home read (`deletable`): custom categories and the
  /// conditional starters (Wedding, Baby, Family, Next visit) can be
  /// deleted. An older server sends nothing: only non-starters.
  final bool? _deletable;
  bool get deletable => _deletable ?? !isStarter;

  /// Accepts both the home-read shape (`hidden`) and a raw row (`hidden_at`).
  factory PlanningCategory.fromJson(Map<String, dynamic> j) => PlanningCategory(
        id: j['id'] as String,
        seedKey: j['seed_key'] as String?,
        name: j['name'] as String,
        icon: j['icon'] as String,
        color: j['color'] as String,
        sortKey: j['sort_key'] as String,
        hidden: (j['hidden'] as bool?) ?? (j['hidden_at'] != null),
        templateEntryId: j['template_entry_id'] as String?,
        entryCount: (j['entry_count'] as num?)?.toInt() ?? 0,
        hasNew: (j['has_new'] as bool?) ?? false,
        templateKey: (j['template_key'] ?? j['seed_key'] ?? j['gallery_key']) as String?,
        deletable: j['deletable'] as bool?,
      );

  PlanningCategory copyWith({String? name, String? icon, String? color, bool? hidden, bool? hasNew}) =>
      PlanningCategory(
        id: id, seedKey: seedKey, name: name ?? this.name, icon: icon ?? this.icon,
        color: color ?? this.color, sortKey: sortKey, hidden: hidden ?? this.hidden,
        templateEntryId: templateEntryId, entryCount: entryCount, hasNew: hasNew ?? this.hasNew,
        templateKey: templateKey, deletable: _deletable,
      );
}

class PlanningMember {
  const PlanningMember({required this.id, required this.displayName});
  final String id;
  final String displayName;

  factory PlanningMember.fromJson(Map<String, dynamic> j) =>
      PlanningMember(id: j['id'] as String, displayName: (j['display_name'] as String?) ?? '');

  String get initial => displayName.isEmpty ? '?' : displayName.characters0;
}

extension on String {
  /// First user-perceived character for avatars, without pulling in
  /// package:characters for one call: first rune is good enough for initials.
  String get characters0 => String.fromCharCode(runes.first).toUpperCase();
}

/// A to-do's ask to the partner: waiting for an answer, or sent back.
enum PlanningAskState { pending, returned }

class PlanningItem {
  const PlanningItem({
    required this.id,
    required this.sortKey,
    required this.text,
    required this.section,
    required this.checkedAt,
    required this.checkedBy,
    required this.assignedTo,
    required this.dueDate,
    required this.version,
    required this.createdAt,
    this.createdBy,
    this.details = const PlanningItemDetails(),
    this.askedBy,
    this.askState,
    this.askNote,
    this.cheeredBy = const [],
    this.lastDone,
    this.amountMinor,
    this.currency,
    this.paidBy,
    this.splitShareMinor,
    this.cells = const {},
    this.dateStart,
    this.dateEnd,
    this.votes = const [],
    this.url,
    this.linkPreview,
    this.wishOwner,
    this.wishGivenAt,
    this.claimedByMe = false,
    this.wishGotSelf = false,
    this.topup = false,
    this.countsFor,
    this.splitPct,
    this.likedByMe = false,
    this.matched = false,
    this.matchedAt,
    this.contact,
  });

  final String id;
  final String sortKey;
  final String text;
  final String? section;
  final DateTime? checkedAt;
  final String? checkedBy;
  final String? assignedTo;
  final DateTime? dueDate;
  final int version;

  final DateTime createdAt;
  final String? createdBy;

  /// Notes, quantity, sub-items, repeat and reminder.
  final PlanningItemDetails details;

  /// Ask the partner to take this on: who asked, where it stands, the answer note.
  final String? askedBy;
  final PlanningAskState? askState;
  final String? askNote;

  /// Who cheered this being done.
  final List<String> cheeredBy;

  /// Last completion of a repeating item; [dueDate] (Round 6) is the due
  /// date that completion was for (a bill's "Paid for December").
  /// The last month done: who ticked it ([by]), when, the due date it was
  /// for, and (an Expenses bill) who paid it ([paidBy], Round 6).
  /// Bills v2: [amountMinor] is what that payment or top-up was.
  final ({String by, DateTime at, DateTime? dueDate, String? paidBy, int? amountMinor})? lastDone;

  /// Expense line fields (integer minor units + ISO code).
  final int? amountMinor;
  final String? currency;
  final String? paidBy;

  /// The other partner's share in minor units; null means an equal split.
  final int? splitShareMinor;

  /// Round 6: the other partner's share as a percentage (0..100), set
  /// instead of [splitShareMinor]; the server works the amount out.
  final int? splitPct;

  /// Table row cells keyed by column key.
  final Map<String, dynamic> cells;

  /// Date poll option range and who it works for.
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final List<String> votes;

  /// A wish (Round 2): its web address and the server-fetched preview; who
  /// wished it (null: "Ours — to sort"); when it was given (both see that);
  /// and whether the caller is the one getting it. Nothing else about a
  /// claim ever reaches the app.
  final String? url;
  final PlanningLinkPreview? linkPreview;
  final String? wishOwner;
  final DateTime? wishGivenAt;
  final bool claimedByMe;

  /// "I got it" (owner 2026-12-07): the wisher got it themselves; it reads
  /// as Given ([wishGivenAt] set) to both of you.
  final bool wishGotSelf;

  /// Bills v2: a prepaid line (electricity units, data): no due date, never
  /// paid off; each top-up goes into its history.
  final bool topup;

  /// A habit mark (Round 5): the day it counts for.
  final DateTime? countsFor;

  /// A pick list row (Round 6): whether I hearted it, and whether we both
  /// did (then [matchedAt] is the later heart). The partner's own heart is
  /// never sent.
  final bool likedByMe;
  final bool matched;
  final DateTime? matchedAt;

  /// A Contacts block's person (Contacts phase 2): name, role, numbers and
  /// addresses, as public.contact_card_ok allows. Null on every other item.
  final ContactCard? contact;

  bool get isChecked => checkedAt != null;

  factory PlanningItem.fromJson(Map<String, dynamic> j) => PlanningItem(
        id: j['id'] as String,
        sortKey: j['sort_key'] as String,
        text: (j['text'] as String?) ?? '',
        section: j['section'] as String?,
        checkedAt: _ts(j['checked_at']),
        checkedBy: j['checked_by'] as String?,
        assignedTo: j['assigned_to'] as String?,
        dueDate: _date(j['due_date']),
        version: (j['version'] as num).toInt(),
        createdAt: _ts(j['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        createdBy: j['created_by'] as String?,
        details: PlanningItemDetails.fromJson(j),
        askedBy: j['asked_by'] as String?,
        askState: switch (j['ask_state']) {
          'pending' => PlanningAskState.pending,
          'returned' => PlanningAskState.returned,
          _ => null,
        },
        askNote: j['ask_note'] as String?,
        cheeredBy: [for (final v in (j['cheered_by'] as List? ?? const [])) v as String],
        lastDone: j['last_done'] is Map
            ? (
                by: (j['last_done'] as Map)['by'] as String,
                at: DateTime.parse((j['last_done'] as Map)['at'] as String),
                dueDate: _date((j['last_done'] as Map)['due_date']),
                paidBy: (j['last_done'] as Map)['paid_by'] as String?,
                amountMinor: ((j['last_done'] as Map)['amount_minor'] as num?)?.toInt(),
              )
            : null,
        amountMinor: (j['amount_minor'] as num?)?.toInt(),
        currency: j['currency'] as String?,
        paidBy: j['paid_by'] as String?,
        splitShareMinor: (j['split_share_minor'] as num?)?.toInt(),
        cells: j['cells'] is Map ? Map<String, dynamic>.from(j['cells'] as Map) : const {},
        dateStart: _date(j['date_start']),
        dateEnd: _date(j['date_end']),
        votes: [for (final v in (j['votes'] as List? ?? const [])) v as String],
        url: j['url'] as String?,
        linkPreview: j['link_preview'] is Map
            ? PlanningLinkPreview.fromJson(Map<String, dynamic>.from(j['link_preview'] as Map))
            : null,
        wishOwner: j['wish_owner'] as String?,
        wishGivenAt: _ts(j['wish_given_at']),
        claimedByMe: j['claimed_by_me'] == true,
        wishGotSelf: j['wish_got_self'] == true,
        topup: j['topup'] == true,
        countsFor: _date(j['counts_for']),
        splitPct: (j['split_pct'] as num?)?.toInt(),
        likedByMe: j['liked_by_me'] == true,
        matched: j['matched'] == true,
        matchedAt: _ts(j['matched_at']),
        contact: ContactCard.tryParse(j['contact']),
      );

  PlanningItem withVotes(List<String> votes) => PlanningItem(
        id: id, sortKey: sortKey, text: text, section: section, checkedAt: checkedAt, checkedBy: checkedBy,
        assignedTo: assignedTo, dueDate: dueDate, version: version, amountMinor: amountMinor, currency: currency,
        paidBy: paidBy, splitShareMinor: splitShareMinor, cells: cells, dateStart: dateStart, dateEnd: dateEnd,
        votes: votes, createdAt: createdAt, createdBy: createdBy, details: details, askedBy: askedBy,
        askState: askState, askNote: askNote, cheeredBy: cheeredBy, lastDone: lastDone,
        url: url, linkPreview: linkPreview, wishOwner: wishOwner, wishGivenAt: wishGivenAt, claimedByMe: claimedByMe,
        wishGotSelf: wishGotSelf, topup: topup,
        countsFor: countsFor, splitPct: splitPct, likedByMe: likedByMe, matched: matched, matchedAt: matchedAt,
        contact: contact,
      );

  /// This row with a new heart state (Round 6), everything else kept.
  PlanningItem withLike({required bool likedByMe, required bool matched, DateTime? matchedAt}) => PlanningItem(
        id: id, sortKey: sortKey, text: text, section: section, checkedAt: checkedAt, checkedBy: checkedBy,
        assignedTo: assignedTo, dueDate: dueDate, version: version, amountMinor: amountMinor, currency: currency,
        paidBy: paidBy, splitShareMinor: splitShareMinor, cells: cells, dateStart: dateStart, dateEnd: dateEnd,
        votes: votes, createdAt: createdAt, createdBy: createdBy, details: details, askedBy: askedBy,
        askState: askState, askNote: askNote, cheeredBy: cheeredBy, lastDone: lastDone,
        url: url, linkPreview: linkPreview, wishOwner: wishOwner, wishGivenAt: wishGivenAt, claimedByMe: claimedByMe,
        wishGotSelf: wishGotSelf, topup: topup,
        countsFor: countsFor, splitPct: splitPct, likedByMe: likedByMe, matched: matched,
        matchedAt: matched ? matchedAt : null,
        contact: contact,
      );

  PlanningItem copyWith({
    String? text,
    String? section,
    bool clearSection = false,
    DateTime? dueDate,
    bool clearDue = false,
    DateTime? checkedAt,
    bool clearChecked = false,
    String? checkedBy,
    String? assignedTo,
    bool clearAssignee = false,
    int? version,
    PlanningItemDetails? details,
    String? askedBy,
    PlanningAskState? askState,
    String? askNote,
    bool clearAsk = false,
    List<String>? cheeredBy,
    bool? claimedByMe,
    DateTime? wishGivenAt,
    bool clearGiven = false,
    bool? wishGotSelf,
    int? amountMinor,
    ContactCard? contact,
  }) =>
      PlanningItem(
        id: id,
        sortKey: sortKey,
        text: text ?? this.text,
        section: clearSection ? null : (section ?? this.section),
        checkedAt: clearChecked ? null : (checkedAt ?? this.checkedAt),
        checkedBy: clearChecked ? null : (checkedBy ?? this.checkedBy),
        assignedTo: clearAssignee ? null : (assignedTo ?? this.assignedTo),
        dueDate: clearDue ? null : (dueDate ?? this.dueDate),
        version: version ?? this.version,
        createdAt: createdAt,
        createdBy: createdBy,
        details: details ?? this.details,
        askedBy: clearAsk ? null : (askedBy ?? this.askedBy),
        askState: clearAsk ? null : (askState ?? this.askState),
        askNote: clearAsk ? null : (askNote ?? this.askNote),
        cheeredBy: cheeredBy ?? this.cheeredBy,
        lastDone: lastDone,
        amountMinor: amountMinor ?? this.amountMinor,
        currency: currency,
        paidBy: paidBy,
        splitShareMinor: splitShareMinor,
        cells: cells,
        dateStart: dateStart,
        dateEnd: dateEnd,
        votes: votes,
        url: url,
        linkPreview: linkPreview,
        wishOwner: wishOwner,
        wishGivenAt: clearGiven ? null : (wishGivenAt ?? this.wishGivenAt),
        claimedByMe: claimedByMe ?? this.claimedByMe,
        wishGotSelf: wishGotSelf ?? this.wishGotSelf,
        topup: topup,
        countsFor: countsFor,
        splitPct: splitPct,
        likedByMe: likedByMe,
        matched: matched,
        matchedAt: matchedAt,
        contact: contact ?? this.contact,
      );
}

/// An idea in "Ideas for {name}" (Round 2): private, only its author ever
/// reads it (the server sends only the caller's).
class PlanningWishIdea {
  const PlanningWishIdea({
    required this.id,
    required this.text,
    required this.version,
    required this.createdAt,
    this.url,
    this.amountMinor,
    this.notes,
    this.fromWish = false,
  });

  final String id;
  final String text;
  final String? url;
  final int? amountMinor;
  final String? notes;

  /// Moved here when the partner removed a wish the caller was getting.
  final bool fromWish;
  final int version;
  final DateTime createdAt;

  factory PlanningWishIdea.fromJson(Map<String, dynamic> j) => PlanningWishIdea(
        id: j['id'] as String,
        text: (j['text'] as String?) ?? '',
        url: j['url'] as String?,
        amountMinor: (j['amount_minor'] as num?)?.toInt(),
        notes: j['notes'] as String?,
        fromWish: j['from_wish'] == true,
        version: (j['version'] as num?)?.toInt() ?? 1,
        createdAt: _ts(j['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
}

/// The caller's private note that the partner removed a wish they were
/// getting (it moved to their Ideas).
class PlanningWishNotice {
  const PlanningWishNotice({required this.id, required this.text, this.wisher, this.got = false});

  final String id;
  final String text;
  final String? wisher;

  /// Why (owner 2026-12-07): the wisher got it themselves; otherwise they
  /// removed it (and it moved to the claimer's Ideas).
  final bool got;

  factory PlanningWishNotice.fromJson(Map<String, dynamic> j) => PlanningWishNotice(
        id: j['id'] as String,
        text: (j['text'] as String?) ?? '',
        wisher: j['wisher'] as String?,
        got: j['kind'] == 'got',
      );
}

/// What a pick list chooses (Round 6): names hide who added each one.
enum PlanningPickKind { names, ideas }

/// A heart's state after set_planning_item_like (Round 6).
class PlanningLikeState {
  const PlanningLikeState({required this.likedByMe, required this.matched, this.matchedAt});

  final bool likedByMe;
  final bool matched;
  final DateTime? matchedAt;

  factory PlanningLikeState.fromJson(Map<String, dynamic> j) => PlanningLikeState(
        likedByMe: j['liked_by_me'] == true,
        matched: j['matched'] == true,
        matchedAt: _ts(j['matched_at']),
      );
}

class PlanningBlock {
  const PlanningBlock({
    required this.id,
    required this.type,
    required this.rawType,
    required this.sortKey,
    required this.payload,
    required this.plainText,
    required this.dateStart,
    required this.dateEnd,
    required this.version,
    required this.items,
    this.targetMinor,
    this.targetCurrency,
    this.computed = const {},
    this.ideas = const [],
    this.wishNotices = const [],
    this.aisleMemory = const {},
    this.shopTrip,
    this.checkins = const [],
    this.checkinMineThisWeek,
    this.itemsMore = false,
    this.createdAt,
  });

  final String id;

  /// When it was added (the countdown's lines count from it); null for a
  /// block just made on this phone, until the server's copy arrives.
  final DateTime? createdAt;
  final PlanningBlockType type;
  final String rawType;
  final String sortKey;
  final Map<String, dynamic> payload;
  final String? plainText;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final int version;
  final List<PlanningItem> items;

  /// Budget (and P4 Progress) target, in typed columns.
  final int? targetMinor;
  final String? targetCurrency;

  /// Server-computed figures (budget spent); empty for other types.
  final Map<String, dynamic> computed;

  /// A Wishlist's private parts, the caller's own only: their ideas and
  /// their "removed" notices.
  final List<PlanningWishIdea> ideas;
  final List<PlanningWishNotice> wishNotices;

  /// Round 3: a shopping list's remembered aisles ({item key: aisle}), and
  /// its open "I'm at the shop" trip.
  final Map<String, String> aisleMemory;
  final PlanningShopTrip? shopTrip;

  /// Round 5, a goal (progress block): its story (the weekly check-ins,
  /// newest first), my check-in this week, and whether there are more
  /// contributions than the newest 60 embedded.
  final List<PlanningGoalCheckin> checkins;
  final String? checkinMineThisWeek;
  final bool itemsMore;

  /// A pick list's kind (Round 6): names (Baby) or ideas; names by default.
  PlanningPickKind get pickKind => payload['kind'] == 'ideas' ? PlanningPickKind.ideas : PlanningPickKind.names;

  /// A checklist the server marks as a shopping list (Round 3).
  bool get isGroceries => type == PlanningBlockType.checklist && payload['mode'] == 'groceries';

  /// What the caller is giving from a Wishlist (their claims + ideas).
  int get giftsMinor => (computed['gifts_minor'] as num?)?.toInt() ?? 0;

  String? get title => payload['title'] as String?;

  /// Round 7: a table grouped by day, through this date column's key.
  String? get groupBy => payload['group_by'] as String?;

  List<PlanningTableColumn> get columns => [
        for (final c in (payload['columns'] as List? ?? const []))
          PlanningTableColumn.fromJson(Map<String, dynamic>.from(c as Map))
      ];

  List<String> get photoPaths => [for (final p in (payload['paths'] as List? ?? const [])) p as String];

  /// A video's details (Memories videos, 102700); null for a photo.
  PlanningVideoMeta? videoMeta(String path) {
    final v = payload['videos'];
    if (!planningIsVideoPath(path) || v is! Map || v[path] is! Map) return null;
    return PlanningVideoMeta.fromJson(Map<String, dynamic>.from(v[path] as Map));
  }

  String? get linkUrl => payload['url'] as String?;
  String? get linkLabel => payload['label'] as String?;
  PlanningLinkPreview? get linkPreview => payload['preview'] is Map
      ? PlanningLinkPreview.fromJson(Map<String, dynamic>.from(payload['preview'] as Map))
      : null;

  PlanningPlace? get place => type == PlanningBlockType.place && payload['name'] is String
      ? PlanningPlace(
          name: payload['name'] as String,
          address: payload['address'] as String?,
          lat: (payload['lat'] as num?)?.toDouble(),
          lng: (payload['lng'] as num?)?.toDouble(),
        )
      : null;

  PlanningBudgetComputed? get budget =>
      type == PlanningBlockType.budget ? PlanningBudgetComputed.fromJson(computed) : null;

  /// The date a Countdown counts to, or null when the plan has none.
  DateTime? get countdownTarget => _date(computed['target_date']);

  /// The Date block a Countdown counts to, or null while there is none.
  String? get countdownDateBlockId => computed['date_block_id'] as String?;

  PlanningProgress? get progress => type == PlanningBlockType.progress
      ? PlanningProgress(
          mode: (payload['mode'] as String?) ?? 'numeric',
          unit: (payload['unit'] as String?) ?? 'count',
          current: (computed['current'] as num?)?.toInt() ?? 0,
          target: targetMinor,
          done: (computed['done'] as num?)?.toInt() ?? 0,
          total: (computed['total'] as num?)?.toInt() ?? 0,
          currency: targetCurrency,
          checklistBlockId: computed['checklist_block_id'] as String?,
          dateBlockId: computed['date_block_id'] as String?,
          targetDate: _date(computed['target_date']),
          startedOn: _date(computed['started_on']),
          weekStart: _date(computed['week_start']),
          markedDays: [for (final d in (computed['marked_days'] as List? ?? const [])) DateTime.parse(d as String)],
          checkinOn: payload['checkin'] == true,
          checkins: checkins,
          myCheckinThisWeek: checkinMineThisWeek,
          itemsMore: itemsMore,
        )
      : null;

  /// A locked poll's options, kept on its Date block.
  List<Map<String, dynamic>> get pollHistory => [
        for (final h in (payload['poll_history'] as List? ?? const [])) Map<String, dynamic>.from(h as Map)
      ];

  /// Quill Delta ops for a text block; a single newline when empty.
  List<Map<String, dynamic>> get delta {
    final raw = payload['delta'];
    if (raw is! List || raw.isEmpty) return const [{'insert': '\n'}];
    return [for (final op in raw) Map<String, dynamic>.from(op as Map)];
  }

  factory PlanningBlock.fromJson(Map<String, dynamic> j) => PlanningBlock(
        id: j['id'] as String,
        type: planningBlockTypeFromWire(j['block_type'] as String),
        rawType: j['block_type'] as String,
        sortKey: j['sort_key'] as String,
        payload: Map<String, dynamic>.from((j['payload'] as Map?) ?? const {}),
        plainText: j['plain_text'] as String?,
        dateStart: _date(j['date_start']),
        dateEnd: _date(j['date_end']),
        version: (j['version'] as num).toInt(),
        items: [
          for (final i in (j['items'] as List? ?? const []))
            PlanningItem.fromJson(Map<String, dynamic>.from(i as Map))
        ],
        targetMinor: (j['target_minor'] as num?)?.toInt(),
        targetCurrency: j['target_currency'] as String?,
        computed: j['computed'] is Map ? Map<String, dynamic>.from(j['computed'] as Map) : const {},
        ideas: [
          for (final d in (j['ideas'] as List? ?? const []))
            PlanningWishIdea.fromJson(Map<String, dynamic>.from(d as Map))
        ],
        wishNotices: [
          for (final n in (j['wish_notices'] as List? ?? const []))
            PlanningWishNotice.fromJson(Map<String, dynamic>.from(n as Map))
        ],
        aisleMemory: {
          if (j['aisle_memory'] is Map)
            for (final e in (j['aisle_memory'] as Map).entries)
              if (e.value is String) e.key as String: e.value as String,
        },
        shopTrip: j['shop_trip'] is Map
            ? PlanningShopTrip.fromJson(Map<String, dynamic>.from(j['shop_trip'] as Map))
            : null,
        checkins: [
          for (final c in (j['checkins'] as List? ?? const []))
            PlanningGoalCheckin.fromJson(Map<String, dynamic>.from(c as Map))
        ],
        checkinMineThisWeek: j['checkin_mine_this_week'] as String?,
        itemsMore: j['items_more'] == true,
        createdAt: _ts(j['created_at']),
      );

  PlanningBlock copyWith({
    List<PlanningItem>? items,
    int? version,
    Map<String, dynamic>? computed,
    List<PlanningWishIdea>? ideas,
    List<PlanningWishNotice>? wishNotices,
    PlanningShopTrip? shopTrip,
    bool clearShopTrip = false,
    // Both dates at once (null start and end clear them).
    ({DateTime? start, DateTime? end})? dates,
  }) => PlanningBlock(
        id: id, type: type, rawType: rawType, sortKey: sortKey, payload: payload,
        plainText: plainText,
        dateStart: dates == null ? dateStart : dates.start,
        dateEnd: dates == null ? dateEnd : dates.end,
        version: version ?? this.version, items: items ?? this.items,
        targetMinor: targetMinor, targetCurrency: targetCurrency, computed: computed ?? this.computed,
        ideas: ideas ?? this.ideas, wishNotices: wishNotices ?? this.wishNotices,
        aisleMemory: aisleMemory,
        shopTrip: clearShopTrip ? null : (shopTrip ?? this.shopTrip),
        checkins: checkins, checkinMineThisWeek: checkinMineThisWeek, itemsMore: itemsMore,
        createdAt: createdAt,
      );
}

/// Where "Done shopping" logs the total (Round 3): the couple's Home & bills
/// plan when there is one, else this plan ([blockId] null: a "Shopping"
/// Expenses block is made).
class PlanningShopTarget {
  const PlanningShopTarget({required this.entryId, this.blockId, required this.title, required this.homeBills});

  final String entryId;
  final String? blockId;
  final String title;
  final bool homeBills;

  factory PlanningShopTarget.fromJson(Map<String, dynamic> j) => PlanningShopTarget(
        entryId: j['entry_id'] as String,
        blockId: j['block_id'] as String?,
        title: (j['title'] as String?) ?? '',
        homeBills: j['home_bills'] == true,
      );
}

/// What a Done shopping total became (Round 3 final review C1): the expense
/// line the server really made, or nothing ([logged] false).
class PlanningShopResult {
  const PlanningShopResult({this.expenseEntryId, this.expenseItemId, this.totalMinor, this.title});

  final String? expenseEntryId;
  final String? expenseItemId;
  final int? totalMinor;

  /// The plan the line went to.
  final String? title;

  bool get logged => expenseItemId != null;

  factory PlanningShopResult.fromJson(Map<String, dynamic> j) => PlanningShopResult(
        expenseEntryId: j['expense_entry_id'] as String?,
        expenseItemId: j['expense_item_id'] as String?,
        totalMinor: (j['total_minor'] as num?)?.toInt(),
        title: j['expense_title'] as String?,
      );
}

/// An open "I'm at the shop" trip on a shopping list (Round 3).
class PlanningShopTrip {
  const PlanningShopTrip({
    required this.id,
    required this.blockId,
    required this.shopper,
    required this.startedAt,
    this.target,
  });

  final String id;
  final String blockId;
  final String shopper;
  final DateTime startedAt;
  final PlanningShopTarget? target;

  factory PlanningShopTrip.fromJson(Map<String, dynamic> j) => PlanningShopTrip(
        id: j['id'] as String,
        blockId: j['block_id'] as String,
        shopper: j['shopper'] as String,
        startedAt: DateTime.parse(j['started_at'] as String),
        target: j['expense_target'] is Map
            ? PlanningShopTarget.fromJson(Map<String, dynamic>.from(j['expense_target'] as Map))
            : null,
      );
}

class PlanningEntry {
  const PlanningEntry({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categorySeedKey,
    required this.isTemplate,
    required this.title,
    required this.status,
    required this.currency,
    required this.lastActivityAt,
    this.pinnedAt,
    this.split,
    this.celebratedAt,
    this.celebrationSeen = true,
    this.purpose,
    this.eventType,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final String? categorySeedKey;
  final bool isTemplate;
  final String title;
  final String status;
  final String currency;
  final DateTime lastActivityAt;
  final DateTime? pinnedAt;

  /// Null when split is off for this plan.
  final PlanningSplit? split;

  /// Round 5: when the goal was reached, and whether this reader has seen
  /// it celebrated (absent: seen, so an older read never celebrates).
  final DateTime? celebratedAt;
  final bool celebrationSeen;

  bool get isPinned => pinnedAt != null;

  /// Round 7: 'date_ideas' marks a Date nights category's shared ideas bank.
  final String? purpose;

  /// The Date nights ideas bank (Round 7): shown as the category's card,
  /// never deleted, finished or copied from its menus.
  bool get isDateBank => purpose == 'date_ideas';

  /// Events (20261214103000): the kind of day (wedding, birthday, …); null
  /// outside Events.
  final String? eventType;

  factory PlanningEntry.fromJson(Map<String, dynamic> j) => PlanningEntry(
        id: j['id'] as String,
        categoryId: j['category_id'] as String,
        categoryName: j['category_name'] as String,
        categorySeedKey: j['category_seed_key'] as String?,
        isTemplate: j['is_template'] as bool,
        title: j['title'] as String,
        status: j['status'] as String,
        currency: j['currency'] as String,
        lastActivityAt: DateTime.parse(j['last_activity_at'] as String),
        pinnedAt: _ts(j['pinned_at']),
        split: j['split'] is Map ? PlanningSplit.fromJson(Map<String, dynamic>.from(j['split'] as Map)) : null,
        celebratedAt: _ts(j['celebrated_at']),
        celebrationSeen: j['celebration_seen'] != false,
        purpose: j['purpose'] as String?,
        eventType: j['event_type'] as String?,
      );
}

class PlanningEntryDetail {
  const PlanningEntryDetail({
    required this.entry,
    required this.members,
    required this.blocks,
    this.activityMuted = false,
  });

  final PlanningEntry entry;
  final List<PlanningMember> members;
  final List<PlanningBlock> blocks;

  /// The caller has muted this plan's activity notifications.
  final bool activityMuted;

  factory PlanningEntryDetail.fromJson(Map<String, dynamic> j) => PlanningEntryDetail(
        activityMuted: (j['activity_muted'] as bool?) ?? false,
        entry: PlanningEntry.fromJson(Map<String, dynamic>.from(j['entry'] as Map)),
        members: [
          for (final m in (j['members'] as List? ?? const []))
            PlanningMember.fromJson(Map<String, dynamic>.from(m as Map))
        ],
        blocks: [
          for (final b in (j['blocks'] as List? ?? const []))
            PlanningBlock.fromJson(Map<String, dynamic>.from(b as Map))
        ],
      );

  PlanningEntryDetail copyWith({PlanningEntry? entry, List<PlanningBlock>? blocks, bool? activityMuted}) =>
      PlanningEntryDetail(
          entry: entry ?? this.entry,
          members: members,
          blocks: blocks ?? this.blocks,
          activityMuted: activityMuted ?? this.activityMuted);

  PlanningMember? member(String? id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }
}

class PlanningEntrySummary {
  const PlanningEntrySummary({
    required this.id,
    required this.title,
    required this.status,
    required this.lastActivityAt,
    required this.dateStart,
    required this.dateEnd,
    required this.checklistDone,
    required this.checklistTotal,
    this.pinned = false,
    this.hasNew = false,
    this.purpose,
    this.eventType,
  });

  final String id;
  final String title;
  final String status;
  final DateTime lastActivityAt;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final int checklistDone;
  final int checklistTotal;
  final bool pinned;

  /// The partner changed it after this person last opened it.
  final bool hasNew;

  /// Round 7: 'date_ideas' marks the Date nights ideas bank.
  final String? purpose;
  bool get isDateBank => purpose == 'date_ideas';

  /// Events: the kind of day; null outside Events.
  final String? eventType;

  PlanningEntrySummary copyWith({bool? pinned, bool? hasNew}) => PlanningEntrySummary(
        id: id, title: title, status: status, lastActivityAt: lastActivityAt, dateStart: dateStart,
        dateEnd: dateEnd, checklistDone: checklistDone, checklistTotal: checklistTotal,
        pinned: pinned ?? this.pinned, hasNew: hasNew ?? this.hasNew, purpose: purpose,
        eventType: eventType,
      );

  factory PlanningEntrySummary.fromJson(Map<String, dynamic> j) => PlanningEntrySummary(
        id: j['id'] as String,
        title: j['title'] as String,
        status: j['status'] as String,
        lastActivityAt: DateTime.parse(j['last_activity_at'] as String),
        dateStart: _date(j['date_start']),
        dateEnd: _date(j['date_end']),
        checklistDone: (j['checklist_done'] as num).toInt(),
        checklistTotal: (j['checklist_total'] as num).toInt(),
        pinned: (j['pinned'] as bool?) ?? false,
        hasNew: (j['has_new'] as bool?) ?? false,
        purpose: j['purpose'] as String?,
        eventType: j['event_type'] as String?,
      );
}

/// Round 7: a Date nights category's ideas bank, from
/// get_planning_date_nights. [hasMatches]: an idea the couple both like
/// (only matches; never one person's like alone).
class PlanningDateNights {
  const PlanningDateNights({required this.ideasEntryId, required this.ideasBlockId, required this.hasMatches});

  final String ideasEntryId;

  /// Null when the couple deleted the bank's list.
  final String? ideasBlockId;
  final bool hasMatches;

  factory PlanningDateNights.fromJson(Map<String, dynamic> j) => PlanningDateNights(
        ideasEntryId: j['ideas_entry_id'] as String,
        ideasBlockId: j['ideas_block_id'] as String?,
        hasMatches: j['has_matches'] == true,
      );
}

/// Round 7: one past date night in the log.
class PlanningDateLogRow {
  const PlanningDateLogRow({
    required this.entryId,
    required this.title,
    required this.status,
    required this.dateStart,
    this.dateEnd,
    this.placeName,
    this.loved,
    this.photoPath,
  });

  final String entryId;
  final String title;
  final String status;
  final DateTime dateStart;
  final DateTime? dateEnd;
  final String? placeName;

  /// The plan's "What we loved" text, without its heading.
  final String? loved;

  /// Date nights v2: the plan's first photo (a storage path), if any.
  final String? photoPath;

  factory PlanningDateLogRow.fromJson(Map<String, dynamic> j) => PlanningDateLogRow(
        entryId: j['entry_id'] as String,
        title: j['title'] as String,
        status: j['status'] as String,
        dateStart: _date(j['date_start'])!,
        dateEnd: _date(j['date_end']),
        placeName: j['place_name'] as String?,
        loved: j['loved'] as String?,
        photoPath: j['photo_path'] as String?,
      );
}

/// Round 7: a page of the date-night log, newest first.
class PlanningDateLogPage {
  const PlanningDateLogPage({required this.rows, this.nextDate, this.nextId});

  final List<PlanningDateLogRow> rows;
  final DateTime? nextDate;
  final String? nextId;

  bool get hasMore => nextId != null;

  factory PlanningDateLogPage.fromJson(Map<String, dynamic> j) {
    final cursor = j['next_cursor'];
    return PlanningDateLogPage(
      rows: [
        for (final r in (j['rows'] as List? ?? const []))
          PlanningDateLogRow.fromJson(Map<String, dynamic>.from(r as Map))
      ],
      nextDate: cursor is Map ? _date(cursor['date']) : null,
      nextId: cursor is Map ? cursor['id'] as String? : null,
    );
  }
}

class PlanningEntriesPage {
  const PlanningEntriesPage({
    required this.entries,
    required this.nextCursorAt,
    required this.nextCursorId,
    this.pinned = const [],
  });

  final List<PlanningEntrySummary> entries;

  /// Pinned plans: on the first page only, never repeated in [entries].
  final List<PlanningEntrySummary> pinned;
  final DateTime? nextCursorAt;
  final String? nextCursorId;

  bool get hasMore => nextCursorId != null;

  factory PlanningEntriesPage.fromJson(Map<String, dynamic> j) {
    final cursor = j['next_cursor'];
    return PlanningEntriesPage(
      entries: [
        for (final e in (j['entries'] as List? ?? const []))
          PlanningEntrySummary.fromJson(Map<String, dynamic>.from(e as Map))
      ],
      nextCursorAt: cursor is Map ? DateTime.parse(cursor['at'] as String) : null,
      nextCursorId: cursor is Map ? cursor['id'] as String : null,
      pinned: [
        for (final e in (j['pinned'] as List? ?? const []))
          PlanningEntrySummary.fromJson(Map<String, dynamic>.from(e as Map))
      ],
    );
  }
}

/// One row of the shared calendar: a plan's date (on each day of its
/// range) or a dated to-do. [entryId] is the plan to open on tap.
enum PlanningCalendarKind { date, item }

class PlanningCalendarEntry {
  const PlanningCalendarEntry({
    required this.kind,
    required this.entryId,
    required this.itemId,
    required this.date,
    required this.title,
    required this.isComplete,
    this.categoryKey,
  });

  final PlanningCalendarKind kind;
  final String entryId;
  final String? itemId;
  final DateTime date;
  final String title;
  final bool isComplete;

  /// The plan's category seed key (102800): a date night is `date_nights`.
  final String? categoryKey;


  factory PlanningCalendarEntry.fromJson(Map<String, dynamic> j) => PlanningCalendarEntry(
        kind: j['entry_kind'] == 'date' ? PlanningCalendarKind.date : PlanningCalendarKind.item,
        entryId: j['entry_id'] as String,
        itemId: j['item_id'] as String?,
        date: DateTime.parse(j['entry_date'] as String),
        title: j['title'] as String,
        isComplete: (j['is_complete'] as bool?) ?? false,
        categoryKey: j['category_key'] as String?,
      );
}

/// The one line the Conversations card shows about Planning.
enum PlanningSummaryKind { overdue, upcoming, recent }

class PlanningSummary {
  const PlanningSummary({required this.kind, required this.entryId, required this.title, required this.contextDate});

  final PlanningSummaryKind kind;
  final String entryId;
  final String title;
  final DateTime? contextDate;

  factory PlanningSummary.fromJson(Map<String, dynamic> j) => PlanningSummary(
        kind: switch (j['kind']) {
          'overdue' => PlanningSummaryKind.overdue,
          'upcoming' => PlanningSummaryKind.upcoming,
          _ => PlanningSummaryKind.recent,
        },
        entryId: j['entry_id'] as String,
        title: j['title'] as String,
        contextDate: _date(j['context_date']),
      );
}

/// A plan as Recent lists it: its summary and the category it's in.
class PlanningRecentEntry {
  const PlanningRecentEntry({
    required this.entry,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
  });

  final PlanningEntrySummary entry;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;

  factory PlanningRecentEntry.fromJson(Map<String, dynamic> j) {
    final c = Map<String, dynamic>.from(j['category'] as Map);
    return PlanningRecentEntry(
      entry: PlanningEntrySummary.fromJson(j),
      categoryId: c['id'] as String,
      categoryName: c['name'] as String,
      categoryIcon: c['icon'] as String,
      categoryColor: c['color'] as String,
    );
  }
}

/// One page of Recent, newest activity first.
/// One plan search found (search_planning_entries): the plan as Recent
/// shows it, and the words around the first match.
class PlanningSearchHit {
  const PlanningSearchHit({required this.recent, required this.excerpt});

  final PlanningRecentEntry recent;
  final String excerpt;

  factory PlanningSearchHit.fromJson(Map<String, dynamic> j) =>
      PlanningSearchHit(recent: PlanningRecentEntry.fromJson(j), excerpt: j['excerpt'] as String? ?? '');
}

/// A page of plan search results, newest activity first.
class PlanningSearchPage {
  const PlanningSearchPage({required this.results, required this.hasMore});

  final List<PlanningSearchHit> results;
  final bool hasMore;

  factory PlanningSearchPage.fromJson(Map<String, dynamic> j) => PlanningSearchPage(
        results: [
          for (final r in (j['results'] as List? ?? const []))
            PlanningSearchHit.fromJson(Map<String, dynamic>.from(r as Map)),
        ],
        hasMore: j['has_more'] == true,
      );
}

class PlanningRecentPage {
  const PlanningRecentPage({
    required this.entries,
    required this.nextCursorAt,
    required this.nextCursorId,
    this.pinned = const [],
  });

  /// Not pinned, newest activity first.
  final List<PlanningRecentEntry> entries;

  /// Pinned plans, newest pin first: on the first page only, never
  /// repeated in [entries].
  final List<PlanningRecentEntry> pinned;
  final DateTime? nextCursorAt;
  final String? nextCursorId;

  bool get hasMore => nextCursorId != null;

  factory PlanningRecentPage.fromJson(Map<String, dynamic> j) {
    final cursor = j['next_cursor'];
    final entries = [
      for (final e in (j['entries'] as List? ?? const []))
        PlanningRecentEntry.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
    // An older server (before 20261204300000) sends no `pinned` and lists
    // pinned plans among the rest: split them out here, in the order given.
    final legacy = !j.containsKey('pinned');
    return PlanningRecentPage(
      entries: legacy ? [for (final r in entries) if (!r.entry.pinned) r] : entries,
      pinned: legacy
          ? [for (final r in entries) if (r.entry.pinned) r]
          : [
              for (final e in (j['pinned'] as List? ?? const []))
                PlanningRecentEntry.fromJson(Map<String, dynamic>.from(e as Map)),
            ],
      nextCursorAt: cursor is Map ? DateTime.parse(cursor['at'] as String) : null,
      nextCursorId: cursor is Map ? cursor['id'] as String : null,
    );
  }
}

/// One open to-do across the couple's plans (`list_planning_todos`): a
/// checklist item with an owner or a due date, any open checklist item in
/// the To-dos category's plans ([inTodosCategory]), or a dated Home & bills
/// Expenses line ([isBill]: reminded like a to-do, but never ticked from
/// the list), with its plan and category.
class PlanningTodo {
  const PlanningTodo({
    required this.id,
    required this.text,
    required this.assignedTo,
    required this.dueDate,
    required this.version,
    required this.blockId,
    required this.entryId,
    required this.entryTitle,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.categorySeedKey,
    this.isBill = false,
    this.inTodosCategory = false,
    this.checkedAt,
    this.checkedBy,
    this.item,
  });

  final String id;

  /// The item itself (Round 1: the To-dos read carries the item object's
  /// fields), for the shared meta line: notes, steps, repeat, the Ask.
  /// Null from a read without them (the Done tab).
  final PlanningItem? item;

  /// When it was ticked off, on this device's clock (Done tab,
  /// `list_planning_done_todos`); null on an open to-do.
  final DateTime? checkedAt;

  /// Who ticked it off; null on an open to-do, or when the server no longer
  /// counts them a member.
  final String? checkedBy;

  /// A Home & bills Expenses line with a due date (server kind 'bill'): no
  /// tick box; it opens its plan. An older server sends no kind: a to-do.
  final bool isBill;

  /// In a plan of the couple's To-dos starter category: listed even with no
  /// owner and no date. An older server sends nothing: false.
  final bool inTodosCategory;
  final String text;
  final String? assignedTo;
  final DateTime? dueDate;
  final int version;
  final String blockId;
  final String entryId;
  final String entryTitle;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final String? categorySeedKey;

  factory PlanningTodo.fromJson(Map<String, dynamic> j) {
    final c = Map<String, dynamic>.from(j['category'] as Map);
    return PlanningTodo(
      id: j['id'] as String,
      text: (j['text'] as String?) ?? '',
      assignedTo: j['assigned_to'] as String?,
      dueDate: _date(j['due_date']),
      version: (j['version'] as num?)?.toInt() ?? 1,
      blockId: j['block_id'] as String,
      entryId: j['entry_id'] as String,
      entryTitle: (j['entry_title'] as String?) ?? '',
      categoryId: c['id'] as String,
      categoryName: (c['name'] as String?) ?? '',
      categoryIcon: (c['icon'] as String?) ?? '',
      categoryColor: (c['color'] as String?) ?? '',
      categorySeedKey: c['seed_key'] as String?,
      isBill: j['kind'] == 'bill',
      inTodosCategory: j['in_todos_category'] == true,
      checkedAt: _ts(j['checked_at'])?.toLocal(),
      checkedBy: j['checked_by'] as String?,
      item: j.containsKey('created_at') && j.containsKey('sort_key') ? PlanningItem.fromJson(j) : null,
    );
  }

  /// This to-do open again (unticked from Done): no tick time, no ticker.
  PlanningTodo get reopened => PlanningTodo(
        id: id,
        text: text,
        assignedTo: assignedTo,
        dueDate: dueDate,
        version: version,
        blockId: blockId,
        entryId: entryId,
        entryTitle: entryTitle,
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryColor: categoryColor,
        categorySeedKey: categorySeedKey,
        isBill: isBill,
        inTodosCategory: inTodosCategory,
        item: item,
      );
}

/// The To-dos list: the couple's members (for "who"), the open to-dos in
/// server order, and whether the server capped the list.
class PlanningTodos {
  const PlanningTodos({required this.members, required this.todos, required this.truncated});

  final List<PlanningMember> members;
  final List<PlanningTodo> todos;
  final bool truncated;

  factory PlanningTodos.fromJson(Map<String, dynamic> j) => PlanningTodos(
        members: [
          for (final m in (j['members'] as List? ?? const []))
            PlanningMember.fromJson(Map<String, dynamic>.from(m as Map)),
        ],
        todos: [
          for (final t in (j['todos'] as List? ?? const []))
            PlanningTodo.fromJson(Map<String, dynamic>.from(t as Map)),
        ],
        truncated: j['truncated'] == true,
      );

  /// The list minus one item.
  PlanningTodos without(String itemId) => PlanningTodos(
      members: members, todos: [for (final t in todos) if (t.id != itemId) t], truncated: truncated);

  /// Puts [t] back at [at] (where it was taken from; clamped), or at the
  /// end; server order is restored on refetch. A row already in the list is
  /// never added twice.
  PlanningTodos withTodo(PlanningTodo t, {int? at}) => todos.any((x) => x.id == t.id)
      ? this
      : PlanningTodos(
          members: members,
          todos: [...todos]..insert(at == null ? todos.length : at.clamp(0, todos.length), t),
          truncated: truncated);
}

/// The Goals template's "Why this matters to us" line (a Text block that
/// starts with it): it stays last when blocks are added (owner 2026-12-06).
bool planningIsWhyLine(PlanningBlock b) =>
    b.type == PlanningBlockType.text && (b.plainText ?? '').trimLeft().startsWith('Why this matters to us');

/// Memories videos (102700): a photo block lists a video's .mp4; its JPEG
/// poster sits beside it at the same name.
bool planningIsVideoPath(String path) => path.endsWith('.mp4');

/// What to show for [path] where a picture goes: a video's poster, else the photo.
String planningPosterPath(String path) =>
    planningIsVideoPath(path) ? '${path.substring(0, path.length - 4)}.jpg' : path;

class PlanningVideoMeta {
  const PlanningVideoMeta({required this.durationMs, required this.width, required this.height});
  final int durationMs;
  final int width;
  final int height;

  factory PlanningVideoMeta.fromJson(Map<String, dynamic> j) => PlanningVideoMeta(
        durationMs: (j['duration_ms'] as num?)?.toInt() ?? 0,
        width: (j['width'] as num?)?.toInt() ?? 0,
        height: (j['height'] as num?)?.toInt() ?? 0,
      );
}

/// A date night (its Where) or a trip (its Destination) with a placed
/// Place block (102800), for the couple map.
class PlanningMapPlace {
  const PlanningMapPlace({
    required this.entryId,
    required this.title,
    required this.dateStart,
    required this.lat,
    required this.lng,
    required this.placeName,
    required this.categoryKey,
  });
  final String entryId;
  final String title;
  final DateTime? dateStart;
  final double lat;
  final double lng;
  final String? placeName;

  /// `date_nights` or `trips`.
  final String categoryKey;

  factory PlanningMapPlace.fromJson(Map<String, dynamic> j) => PlanningMapPlace(
        entryId: j['entry_id'] as String,
        title: j['title'] as String? ?? '',
        dateStart: j['date_start'] == null ? null : DateTime.parse(j['date_start'] as String),
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        placeName: j['place_name'] as String?,
        categoryKey: j['category_key'] as String? ?? 'date_nights',
      );
}
