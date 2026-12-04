/// Planning models. Plain immutable classes with fromJson, matching
/// the app's model style. JSON shapes: migrations 20261012200200..0400.
library;

enum PlanningBlockType {
  text, checklist, date, table, photo, link, place, expenses, budget,
  datePoll, countdown, progress, dualClock, unsupported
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
      _ => PlanningBlockType.unsupported,
    };

String planningBlockTypeToWire(PlanningBlockType type) => switch (type) {
      PlanningBlockType.unsupported => throw ArgumentError('unsupported has no wire form'),
      PlanningBlockType.datePoll => 'date_poll',
      PlanningBlockType.dualClock => 'dual_clock',
      _ => type.name,
    };

/// A table column's value type; cells are validated per type by the server.
/// [person]: one of the couple, by member id.
enum PlanningColumnType { text, number, money, date, check, person }

class PlanningTableColumn {
  const PlanningTableColumn({required this.key, required this.label, required this.type, this.hint});

  final String key;
  final String label;
  final PlanningColumnType type;

  /// A short example for the column's empty field ("Shop or website"), set
  /// by templates; null for most columns.
  final String? hint;

  factory PlanningTableColumn.fromJson(Map<String, dynamic> j) => PlanningTableColumn(
        key: j['key'] as String,
        label: (j['label'] as String?) ?? '',
        type: PlanningColumnType.values.firstWhere((t) => t.name == j['type'], orElse: () => PlanningColumnType.text),
        hint: j['hint'] as String?,
      );

  Map<String, dynamic> toJson() => {'key': key, 'label': label, 'type': type.name, if (hint != null) 'hint': hint};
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
/// block, or a table's money columns.
enum PlanningBudgetSource { all, expenses, table }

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
  });

  final String mode;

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
  bool get isMoney => !isChecklist && unit == 'money';

  double get fraction {
    if (isChecklist) return total == 0 ? 0 : done / total;
    final t = target ?? 0;
    return t <= 0 ? 0 : (current / t).clamp(0, 1).toDouble();
  }

  bool get isComplete => isChecklist ? total > 0 && done == total : (target ?? 0) > 0 && current >= target!;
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
        deletable: j['deletable'] as bool?,
      );

  PlanningCategory copyWith({String? name, String? icon, String? color, bool? hidden, bool? hasNew}) =>
      PlanningCategory(
        id: id, seedKey: seedKey, name: name ?? this.name, icon: icon ?? this.icon,
        color: color ?? this.color, sortKey: sortKey, hidden: hidden ?? this.hidden,
        templateEntryId: templateEntryId, entryCount: entryCount, hasNew: hasNew ?? this.hasNew,
        deletable: _deletable,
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
    this.amountMinor,
    this.currency,
    this.paidBy,
    this.splitShareMinor,
    this.cells = const {},
    this.dateStart,
    this.dateEnd,
    this.votes = const [],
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

  /// Expense line fields (integer minor units + ISO code).
  final int? amountMinor;
  final String? currency;
  final String? paidBy;

  /// The other partner's share in minor units; null means an equal split.
  final int? splitShareMinor;

  /// Table row cells keyed by column key.
  final Map<String, dynamic> cells;

  /// Date poll option range and who it works for.
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final List<String> votes;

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
        amountMinor: (j['amount_minor'] as num?)?.toInt(),
        currency: j['currency'] as String?,
        paidBy: j['paid_by'] as String?,
        splitShareMinor: (j['split_share_minor'] as num?)?.toInt(),
        cells: j['cells'] is Map ? Map<String, dynamic>.from(j['cells'] as Map) : const {},
        dateStart: _date(j['date_start']),
        dateEnd: _date(j['date_end']),
        votes: [for (final v in (j['votes'] as List? ?? const [])) v as String],
      );

  PlanningItem withVotes(List<String> votes) => PlanningItem(
        id: id, sortKey: sortKey, text: text, section: section, checkedAt: checkedAt, checkedBy: checkedBy,
        assignedTo: assignedTo, dueDate: dueDate, version: version, amountMinor: amountMinor, currency: currency,
        paidBy: paidBy, splitShareMinor: splitShareMinor, cells: cells, dateStart: dateStart, dateEnd: dateEnd,
        votes: votes,
      );

  PlanningItem copyWith({
    String? text,
    String? section,
    DateTime? checkedAt,
    bool clearChecked = false,
    String? checkedBy,
    String? assignedTo,
    bool clearAssignee = false,
    int? version,
  }) =>
      PlanningItem(
        id: id,
        sortKey: sortKey,
        text: text ?? this.text,
        section: section ?? this.section,
        checkedAt: clearChecked ? null : (checkedAt ?? this.checkedAt),
        checkedBy: clearChecked ? null : (checkedBy ?? this.checkedBy),
        assignedTo: clearAssignee ? null : (assignedTo ?? this.assignedTo),
        dueDate: dueDate,
        version: version ?? this.version,
        amountMinor: amountMinor,
        currency: currency,
        paidBy: paidBy,
        splitShareMinor: splitShareMinor,
        cells: cells,
        dateStart: dateStart,
        dateEnd: dateEnd,
        votes: votes,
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
  });

  final String id;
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

  String? get title => payload['title'] as String?;

  List<PlanningTableColumn> get columns => [
        for (final c in (payload['columns'] as List? ?? const []))
          PlanningTableColumn.fromJson(Map<String, dynamic>.from(c as Map))
      ];

  List<String> get photoPaths => [for (final p in (payload['paths'] as List? ?? const [])) p as String];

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
      );

  PlanningBlock copyWith({List<PlanningItem>? items, int? version, Map<String, dynamic>? computed}) => PlanningBlock(
        id: id, type: type, rawType: rawType, sortKey: sortKey, payload: payload,
        plainText: plainText, dateStart: dateStart, dateEnd: dateEnd,
        version: version ?? this.version, items: items ?? this.items,
        targetMinor: targetMinor, targetCurrency: targetCurrency, computed: computed ?? this.computed,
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

  bool get isPinned => pinnedAt != null;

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
      );
}

class PlanningEntryDetail {
  const PlanningEntryDetail({required this.entry, required this.members, required this.blocks});

  final PlanningEntry entry;
  final List<PlanningMember> members;
  final List<PlanningBlock> blocks;

  factory PlanningEntryDetail.fromJson(Map<String, dynamic> j) => PlanningEntryDetail(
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

  PlanningEntryDetail copyWith({PlanningEntry? entry, List<PlanningBlock>? blocks}) =>
      PlanningEntryDetail(entry: entry ?? this.entry, members: members, blocks: blocks ?? this.blocks);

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

  PlanningEntrySummary copyWith({bool? pinned, bool? hasNew}) => PlanningEntrySummary(
        id: id, title: title, status: status, lastActivityAt: lastActivityAt, dateStart: dateStart,
        dateEnd: dateEnd, checklistDone: checklistDone, checklistTotal: checklistTotal,
        pinned: pinned ?? this.pinned, hasNew: hasNew ?? this.hasNew,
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
      );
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
  });

  final PlanningCalendarKind kind;
  final String entryId;
  final String? itemId;
  final DateTime date;
  final String title;
  final bool isComplete;

  factory PlanningCalendarEntry.fromJson(Map<String, dynamic> j) => PlanningCalendarEntry(
        kind: j['entry_kind'] == 'date' ? PlanningCalendarKind.date : PlanningCalendarKind.item,
        entryId: j['entry_id'] as String,
        itemId: j['item_id'] as String?,
        date: DateTime.parse(j['entry_date'] as String),
        title: j['title'] as String,
        isComplete: (j['is_complete'] as bool?) ?? false,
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
class PlanningRecentPage {
  const PlanningRecentPage({
    required this.entries,
    required this.nextCursorAt,
    required this.nextCursorId,
  });

  final List<PlanningRecentEntry> entries;
  final DateTime? nextCursorAt;
  final String? nextCursorId;

  bool get hasMore => nextCursorId != null;

  factory PlanningRecentPage.fromJson(Map<String, dynamic> j) {
    final cursor = j['next_cursor'];
    return PlanningRecentPage(
      entries: [
        for (final e in (j['entries'] as List? ?? const []))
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
  });

  final String id;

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
    );
  }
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

  /// Puts [t] back (at the end; server order is restored on refetch). A row
  /// already in the list is never added twice.
  PlanningTodos withTodo(PlanningTodo t) => todos.any((x) => x.id == t.id)
      ? this
      : PlanningTodos(members: members, todos: [...todos, t], truncated: truncated);
}
