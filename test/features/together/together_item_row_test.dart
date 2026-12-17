import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart' show planningTone;
import 'package:attune/features/planning/presentation/widgets/date_night_hero.dart' show planningDateLook;
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:attune/features/reminders/presentation/reminder_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = lookupAppLocalizations(const Locale('en'));

TogetherItem _event({
  List<String> who = const ['ama', 'kofi'],
  TogetherVisibility visibility = TogetherVisibility.shared,
  String createdBy = 'ama',
  String title = 'Dinner',
  DateTime? startsAt,
}) => TogetherItem(
  kind: TogetherItemKind.event,
  id: 'e1',
  date: DateTime(2026, 11, 2),
  startsAt: startsAt ?? DateTime(2026, 11, 2, 19),
  endsAt: DateTime(2026, 11, 2, 21),
  allDay: false,
  title: title,
  participantIds: who,
  createdBy: createdBy,
  visibility: visibility,
);

Future<void> _pump(WidgetTester t, Widget w) => t.pumpWidget(
  ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: w)),
  ),
);

TogetherItem _planningItem(Map<String, dynamic> ref) => TogetherItem(
  kind: TogetherItemKind.planningItem,
  id: 'i1',
  date: DateTime(2026, 11, 2),
  startsAt: null,
  endsAt: null,
  allDay: true,
  title: 'Rent',
  participantIds: const ['ama', 'kofi'],
  createdBy: null,
  visibility: TogetherVisibility.shared,
  sourceRef: ref,
);

TogetherItem _planningDate(String title, Map<String, dynamic> ref) => TogetherItem(
  kind: TogetherItemKind.planningDate,
  id: 'p1',
  date: DateTime(2026, 11, 2),
  startsAt: null,
  endsAt: null,
  allDay: true,
  title: title,
  participantIds: const ['ama', 'kofi'],
  createdBy: null,
  visibility: TogetherVisibility.shared,
  sourceRef: ref,
);

Color _circle(WidgetTester t) =>
    t.widget<InfoRowWidget>(find.byType(InfoRowWidget)).backgroundColor!;

void main() {
  // A bill from an Expenses block is a payment, not a to-do.
  testWidgets('a bill reads Bill with a payment icon; a to-do stays a To-do', (t) async {
    await _pump(t, TogetherItemRow(item: _planningItem({'entry_id': 'e1', 'is_complete': false, 'block_type': 'expenses'}),
        me: 'ama', partnerName: 'Kofi', onTap: () {}));
    expect(find.textContaining('Bill'), findsOneWidget);
    expect(find.textContaining('To-do'), findsNothing);
    expect(find.byIcon(Icons.payments_outlined), findsOneWidget);

    await _pump(t, TogetherItemRow(item: _planningItem({'entry_id': 'e1', 'is_complete': false, 'block_type': 'checklist'}),
        me: 'ama', partnerName: 'Kofi', onTap: () {}));
    expect(find.textContaining('To-do'), findsOneWidget);
    expect(find.byIcon(Icons.payments_outlined), findsNothing);
  });

  testWidgets('a paid bill is struck through, like a done to-do', (t) async {
    await _pump(t, TogetherItemRow(item: _planningItem({'entry_id': 'e1', 'is_complete': true, 'block_type': 'expenses'}),
        me: 'ama', partnerName: 'Kofi', onTap: () {}));
    expect(t.widget<Text>(find.text('Rent')).style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('shows time and who, from my side', (t) async {
    var tapped = false;
    await _pump(
      t,
      TogetherItemRow(
        item: _event(),
        me: 'ama',
        partnerName: 'Kofi',
        coupleName: 'The Harolds',
        onTap: () => tapped = true,
      ),
    );
    expect(find.text('Dinner'), findsOneWidget);
    expect(find.textContaining('The Harolds'), findsOneWidget); // the couple, by their name
    expect(find.textContaining('7:00'), findsOneWidget);
    await t.tap(find.text('Dinner'));
    expect(tapped, isTrue);
  });

  testWidgets("the partner's own event names them", (t) async {
    await _pump(
      t,
      TogetherItemRow(
        item: _event(who: ['kofi'], createdBy: 'kofi'),
        me: 'ama',
        partnerName: 'Kofi',
      ),
    );
    expect(find.textContaining('Kofi'), findsOneWidget);
  });

  testWidgets('a lead line comes first', (t) async {
    await _pump(
      t,
      TogetherItemRow(
        item: _event(),
        me: 'ama',
        partnerName: 'Kofi',
        lead: 'In 12 days',
      ),
    );
    expect(find.textContaining('In 12 days'), findsOneWidget);
  });

  testWidgets('a reminder: its occasion in the circle and at the end', (t) async {
    await _pump(
      t,
      TogetherItemRow(
        item: TogetherItem(
          kind: TogetherItemKind.reminder,
          id: 'r1',
          date: DateTime(2026, 11, 14),
          allDay: true,
          title: "Ama's birthday",
          participantIds: const ['ama', 'kofi'],
          sourceRef: const {'reminder_type': 'birthday', 'recurrence': 'yearly'},
        ),
        me: 'ama',
        partnerName: 'Kofi',
        lead: 'In 12 days',
      ),
    );
    // The circle and the end both say birthday.
    expect(find.byIcon(Icons.cake), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is ReminderOccasionIcon && w.type == 'birthday'), findsOneWidget);
    expect(find.text('In 12 days - Reminder'), findsOneWidget);
  });

  testWidgets('an event keeps its plain row (no trailing icon)', (t) async {
    await _pump(t, TogetherItemRow(item: _event(), me: 'ama', partnerName: 'Kofi'));
    expect(find.byWidgetPredicate((w) => w is ReminderOccasionIcon && w.type == 'birthday'), findsNothing);
    expect(find.byIcon(Icons.notifications_rounded), findsNothing);
  });

  test('who labels', () {
    expect(togetherWhoLabel(_l, TogetherWho.me, 'Kofi'), 'You');
    expect(togetherWhoLabel(_l, TogetherWho.partner, 'Kofi'), 'Kofi');
    expect(togetherWhoLabel(_l, TogetherWho.us, 'Kofi', coupleName: 'The Harolds'), 'The Harolds');
    // No name chosen yet: the placeholder.
    expect(togetherWhoLabel(_l, TogetherWho.us, 'Kofi'), 'Couples');
  });

  testWidgets(
    "a partner's busy block reads Busy, names no one, and can't be opened",
    (t) async {
      var tapped = false;
      await _pump(
        t,
        TogetherItemRow(
          item: _event(
            who: ['kofi'],
            createdBy: 'kofi',
            visibility: TogetherVisibility.busyOnly,
            title: 'Busy',
          ),
          me: 'ama',
          partnerName: 'Kofi',
          onTap: () => tapped = true,
        ),
      );
      expect(find.text('Busy'), findsOneWidget);
      expect(find.textContaining('Kofi'), findsNothing);
      await t.tap(find.text('Busy'));
      expect(tapped, isFalse);
    },
  );

  test('isMaskedFor: only a busy block someone else made', () {
    final busy = _event(
      who: ['kofi'],
      createdBy: 'kofi',
      visibility: TogetherVisibility.busyOnly,
    );
    expect(busy.isMaskedFor('ama'), isTrue);
    expect(busy.isMaskedFor('kofi'), isFalse);
    expect(_event().isMaskedFor('ama'), isFalse);
  });

  // The Agenda shows each plan as Planning does (owner 2026-12-08).
  group('a plan looks as it does in Planning', () {
    const garden = {
      'entry_id': 'e1', 'category_name': 'Garden', 'category_icon': 'sun',
      'category_color': 'amber', 'category_key': null, 'event_type': null,
    };

    testWidgets("a plan: its category's icon and colour, and its name instead of Plan", (t) async {
      await _pump(t, TogetherItemRow(item: _planningDate('Spring beds', garden), me: 'ama', partnerName: 'Kofi'));
      expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);
      expect(find.byIcon(Icons.checklist_rounded), findsNothing);
      expect(find.textContaining('Garden'), findsOneWidget);
      expect(find.textContaining('Plan'), findsNothing);
      final ctx = t.element(find.byType(TogetherItemRow));
      expect(_circle(t), planningTone(ctx, 'amber').container);
    });

    testWidgets('a date night: the idea\'s own icon, and "Date night"', (t) async {
      await _pump(t, TogetherItemRow(
          item: _planningDate('Beach day', {
            'entry_id': 'e1', 'category_name': 'Date nights', 'category_icon': 'heart',
            'category_color': 'violet', 'category_key': 'date_nights',
          }),
          me: 'ama', partnerName: 'Kofi'));
      expect(find.byIcon(planningDateLook('Beach day').icon), findsOneWidget);
      expect(find.textContaining('Date night'), findsOneWidget);
      final ctx = t.element(find.byType(TogetherItemRow));
      expect(_circle(t), planningTone(ctx, planningDateLook('Beach day').color).container);
    });

    testWidgets("an event: its kind's icon and name; Something else says Events", (t) async {
      Map<String, dynamic> ev(String? kind) => {
            'entry_id': 'e1', 'category_name': 'Events', 'category_icon': 'party',
            'category_color': 'violet', 'category_key': 'events', 'event_type': kind,
          };
      await _pump(t, TogetherItemRow(item: _planningDate("Ama's 30th", ev('birthday')), me: 'ama', partnerName: 'Kofi'));
      expect(find.byIcon(Icons.cake_rounded), findsOneWidget);
      expect(find.textContaining('Birthday'), findsOneWidget);

      await _pump(t, TogetherItemRow(item: _planningDate('Do', ev('other')), me: 'ama', partnerName: 'Kofi'));
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(find.textContaining('Events'), findsOneWidget);
    });

    testWidgets('a bill keeps its payment icon and Bill, in its category\'s colour', (t) async {
      await _pump(t, TogetherItemRow(
          item: _planningItem({...garden, 'is_complete': false, 'block_type': 'expenses'}),
          me: 'ama', partnerName: 'Kofi'));
      expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
      expect(find.textContaining('Bill'), findsOneWidget);
      final ctx = t.element(find.byType(TogetherItemRow));
      expect(_circle(t), planningTone(ctx, 'amber').container);
    });

    testWidgets('a row from an older feed (no category) keeps the plain look', (t) async {
      await _pump(t, TogetherItemRow(item: _planningDate('Old', {'entry_id': 'e1'}), me: 'ama', partnerName: 'Kofi'));
      expect(find.byIcon(Icons.checklist_rounded), findsOneWidget);
      expect(find.textContaining('Plan'), findsOneWidget);
    });

    testWidgets('an unknown icon or colour key still draws', (t) async {
      await _pump(t, TogetherItemRow(
          item: _planningDate('X', {'entry_id': 'e1', 'category_name': 'New', 'category_icon': 'rocket', 'category_color': 'neon'}),
          me: 'ama', partnerName: 'Kofi'));
      expect(t.takeException(), isNull);
      expect(find.textContaining('New'), findsOneWidget);
    });
  });

  testWidgets('a reminder: the circle filled, the end in outline', (t) async {
    await _pump(
      t,
      TogetherItemRow(
        item: TogetherItem(
          kind: TogetherItemKind.reminder,
          id: 'r1',
          date: DateTime(2026, 11, 14),
          allDay: true,
          title: 'Our anniversary',
          participantIds: const ['ama', 'kofi'],
          sourceRef: const {'reminder_type': 'anniversary'},
        ),
        me: 'ama',
        partnerName: 'Kofi',
      ),
    );
    expect(find.byIcon(Icons.celebration), findsOneWidget);
    final end = t.widget<Text>(
      find.descendant(of: find.byType(ReminderOccasionIcon), matching: find.byType(Text)),
    );
    expect(end.style!.foreground!.style, PaintingStyle.stroke);
  });

  group('both of you (owner 2026-12-12)', () {
    Widget row(TogetherItem item) => TogetherItemRow(
      item: item,
      me: 'ama',
      partnerName: 'Kofi',
      coupleName: 'The Harolds',
    );

    testWidgets('an event that is both of yours ends with the two-person mark', (t) async {
      await _pump(t, row(_event()));
      expect(find.byIcon(Icons.people_rounded), findsOneWidget);
      expect(find.bySemanticsLabel('With The Harolds'), findsOneWidget);
    });

    testWidgets('mine alone, Kofi\'s alone or a masked busy block: no mark', (t) async {
      for (final item in [
        _event(who: const ['ama']),
        _event(who: const ['kofi'], createdBy: 'kofi'),
        _event(visibility: TogetherVisibility.busyOnly, createdBy: 'kofi'),
      ]) {
        await _pump(t, row(item));
        expect(find.byIcon(Icons.people_rounded), findsNothing, reason: item.participantIds.join());
      }
    });

    testWidgets('plans and reminders are always both of yours: no mark', (t) async {
      await _pump(t, row(_planningItem(const {})));
      expect(find.byIcon(Icons.people_rounded), findsNothing);
    });
  });

  group('today (owner 2026-12-12)', () {
    Widget row(String? lead, {bool today = false}) => TogetherItemRow(
      item: _event(),
      me: 'ama',
      partnerName: 'Kofi',
      coupleName: 'The Harolds',
      lead: lead,
      today: today,
    );

    testWidgets('today: a faint primary Today pill starts the second line', (t) async {
      await _pump(t, row('Today', today: true));
      final pill = find.byKey(const ValueKey('together-today-pill'));
      expect(pill, findsOneWidget);
      expect(find.descendant(of: pill, matching: find.text('Today')), findsOneWidget);
      final box = t.widget<Container>(pill).decoration! as BoxDecoration;
      expect((box.border! as Border).top.color.a, closeTo(0.3, 0.01), reason: 'a very faint outline');
      expect(box.color!.a, closeTo(0.12, 0.01), reason: 'a faint primary fill');
      // Said once: the line after the pill doesn't repeat it.
      expect(find.textContaining('Today -'), findsNothing);
      expect(find.textContaining('7:00'), findsOneWidget);
      // Under the title.
      expect(t.getTopLeft(pill).dy, greaterThan(t.getBottomLeft(find.text('Dinner')).dy));
    });

    testWidgets('the pill goes by the flag, not the lead\'s words', (t) async {
      // A lead in another language still gives way to the pill.
      await _pump(t, row('Heute', today: true));
      expect(find.byKey(const ValueKey('together-today-pill')), findsOneWidget);
      expect(find.textContaining('Heute'), findsNothing);
    });

    testWidgets('any other day: no pill, the countdown stays words', (t) async {
      await _pump(t, row('Tomorrow'));
      expect(find.byKey(const ValueKey('together-today-pill')), findsNothing);
      expect(find.textContaining('Tomorrow'), findsOneWidget);
    });
  });
}
