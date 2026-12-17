// Contacts phase 2: the Planning Contacts block — the model's wire form,
// the rows, add (from the phone's picker), edit, remove with Undo, Send in
// chat, reorder, offline adds, and the Insert entry.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_picker.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_feature_notes.dart';
import 'package:attune/features/planning/domain/planning_outbox.dart';
import 'package:attune/features/planning/presentation/planning_contact_share.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/block_tool_tray.dart';
import 'package:attune/features/planning/presentation/widgets/contacts_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../chat/support/chat_test_harness.dart' show activeConversation;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

const _kofi = {
  'name': 'Kofi Mensah',
  'role': 'Caterer',
  'phones': ['+233 24 123 4567'],
  'emails': ['kofi@example.com'],
};
const _esi = {
  'name': 'Esi Owusu',
  'emails': ['esi@example.com'],
};

Map<String, dynamic> _contact(
  String id,
  Map<String, dynamic> card, {
  String sort = 'm',
  int version = 1,
}) => {
  ...fakeItemJson(
    id: id,
    text: card['name'] as String,
    sortKey: '$sort$id',
    version: version,
  ),
  'notes': card['role'],
  'contact': card,
};

class _FakePicker implements ContactPicker {
  _FakePicker(this.result);
  final ContactCard? result;

  @override
  Future<ContactCard?> pick() async => result;
}

class _Sent {
  final List<(String, ContactCard)> calls = [];
  bool ok = true;
  Future<bool> send(
    WidgetRef ref,
    String relationshipId,
    ContactCard card,
  ) async {
    calls.add((relationshipId, card));
    return ok;
  }
}

FakePlanningGateway _gateway({List<Map<String, dynamic>>? items}) {
  final rows =
      items ??
      [_contact('k1', _kofi, sort: 'a'), _contact('e1', _esi, sort: 'b')];
  return FakePlanningGateway({
    'get_planning_entry':
        (_) => fakeEntryDetailJson(
          blocks: [
            fakeBlockJson(
              id: 'cb',
              type: 'contacts',
              payload: {'title': 'Suppliers'},
              items: rows,
            ),
          ],
        ),
    'save_planning_rich_item': (p) {
      final card = Map<String, dynamic>.from(
        (p['p_fields'] as Map)['contact'] as Map,
      );
      final version = p['p_version'] as int?;
      return _contact(
        p['p_id'] as String,
        card,
        sort: 'z',
        version: (version ?? 0) + 1,
      );
    },
    'delete_planning_block_item': (_) => <String, dynamic>{},
    'restore_planning_block_item':
        (p) => rows.firstWhere((r) => r['id'] == p['p_id']),
    'move_planning_block_item':
        (p) => {
          ...rows.firstWhere((r) => r['id'] == p['p_id']),
          'sort_key': '0',
        },
    'add_planning_block':
        (p) => fakeBlockJson(
          id: p['p_id'] as String,
          type: p['p_block_type'] as String,
          payload: Map<String, dynamic>.from(p['p_payload'] as Map),
        ),
  });
}

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  ContactPicker? picker,
  _Sent? sent,
  bool sendEnabled = true,
  MemoryOutboxStore? store,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    planningTestApp(
      g,
      _screen,
      store: store,
      coupleName: 'Ama & Kofi',
      overrides: [
        if (picker != null) contactPickerProvider.overrideWithValue(picker),
        planningContactSendEnabledProvider.overrideWith(
          (ref) async => sendEnabled,
        ),
        planningContactSenderProvider.overrideWithValue((sent ?? _Sent()).send),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('model', () {
    test('the wire form round-trips', () {
      expect(planningBlockTypeFromWire('contacts'), PlanningBlockType.contacts);
      expect(planningBlockTypeToWire(PlanningBlockType.contacts), 'contacts');
    });

    test('an item carries its contact; other items carry none', () {
      final item = PlanningItem.fromJson(_contact('k1', _kofi));
      expect(
        item.contact,
        const ContactCard(
          name: 'Kofi Mensah',
          role: 'Caterer',
          phones: ['+233 24 123 4567'],
          emails: ['kofi@example.com'],
        ),
      );
      expect(item.text, 'Kofi Mensah');
      expect(
        item.copyWith(text: 'x').contact,
        item.contact,
        reason: 'copyWith keeps the card',
      );
      expect(item.withVotes(const []).contact, item.contact);
      expect(PlanningItem.fromJson(fakeItemJson(id: 'i1')).contact, isNull);
    });

    test('the block reads as a Contacts block with a feature note', () {
      final b = PlanningBlock.fromJson(
        fakeBlockJson(
          id: 'cb',
          type: 'contacts',
          payload: {'title': 'Suppliers'},
          items: [_contact('k1', _kofi)],
        ),
      );
      expect(b.type, PlanningBlockType.contacts);
      expect(b.title, 'Suppliers');
      expect(planningFeatureOf(b), PlanningFeature.contacts);
      final note = planningFeatureNote(_en, PlanningFeature.contacts);
      expect(note.body, isNot(contains(RegExp(r'\d'))));
    });

    test("Send in chat only ever picks this couple's own chat", () {
      final other = activeConversation('rel-old');
      final ours = activeConversation('r1');
      expect(planningCoupleChatFor([other, ours], 'r1')?.relationshipId, 'r1');
      expect(
        planningCoupleChatFor([other], 'r1'),
        isNull,
        reason: 'never another chat',
      );
      expect(planningCoupleChatFor(const [], 'r1'), isNull);
    });

    test('Insert offers Contacts', () {
      final l = lookupAppLocalizations(const Locale('en'));
      final tool =
          planningBlockTools(l)
              .where((t) => t.$1 == PlanningBlockType.contacts)
              .single;
      expect(tool.$3, 'Contacts');
      expect(planningBlockLabel(l, PlanningBlockType.contacts), 'Contacts');
    });
  });

  testWidgets(
    'rows: name and role; call and text only when there is a number',
    (tester) async {
      await _pump(tester, _gateway());
      expect(find.text('Suppliers'), findsOneWidget);
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('Caterer'), findsOneWidget);
      expect(find.text('Esi Owusu'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('contact-quick-call-k1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('contact-quick-text-k1')),
        findsOneWidget,
      );
      expect(find.byTooltip('Call Kofi Mensah'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('contact-quick-call-e1')),
        findsNothing,
        reason: 'Esi has only an email',
      );
      // The rows never show a number or an address.
      expect(find.textContaining('4567'), findsNothing);
      expect(find.textContaining('@'), findsNothing);
      expect(find.text(AppLocalizationsEn().planning_contactsEmpty), findsNothing);
    },
  );

  testWidgets('empty: a helpful sentence and Add a contact', (tester) async {
    await _pump(tester, _gateway(items: const []));
    expect(find.text(AppLocalizationsEn().planning_contactsEmpty), findsOneWidget);
    expect(find.text('Add a contact'), findsWidgets);
  });

  testWidgets('add: choose from the phone, then Add saves the card', (
    tester,
  ) async {
    final g = _gateway(items: const []);
    await _pump(
      tester,
      g,
      picker: _FakePicker(
        const ContactCard(name: 'Yaw Boateng', phones: ['020 555 0101']),
      ),
    );
    await _tap(tester, find.byKey(const ValueKey('contacts-add')));
    await _tap(tester, find.byKey(const ValueKey('contact-form-pick')));
    await tester.enterText(_field('contact-form-role'), 'Photographer');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Add').last);
    final call = g.callsTo('save_planning_rich_item').single;
    expect(call['p_version'], isNull);
    expect(call['p_fields'], {
      'contact': {
        'name': 'Yaw Boateng',
        'role': 'Photographer',
        'phones': ['020 555 0101'],
      },
    });
    expect(find.text('Yaw Boateng'), findsOneWidget);
    expect(find.text('Photographer'), findsOneWidget);
    expect(find.text(AppLocalizationsEn().planning_contactsEmpty), findsNothing);
  });

  testWidgets('add offline: the row shows at once and waits in the outbox', (
    tester,
  ) async {
    final g = _gateway(items: const []);
    g.handlers['save_planning_rich_item'] =
        (_) => throw Exception('SocketException: offline');
    final store = MemoryOutboxStore();
    await _pump(
      tester,
      g,
      store: store,
      picker: _FakePicker(
        const ContactCard(name: 'Yaw Boateng', phones: ['020 555 0101']),
      ),
    );
    await _tap(tester, find.byKey(const ValueKey('contacts-add')));
    await _tap(tester, find.byKey(const ValueKey('contact-form-pick')));
    await _tap(tester, find.text('Add').last);
    expect(find.text('Yaw Boateng'), findsOneWidget);
    final queued = [for (final j in await store.read()) OutboxOp.fromJson(j)];
    expect(queued.whereType<SaveRichItemOp>().single.fieldsJson['contact'], {
      'name': 'Yaw Boateng',
      'phones': ['020 555 0101'],
    });
  });

  testWidgets(
    'tap a row: the actions sheet with Send in chat, Edit and Remove',
    (tester) async {
      await _pump(tester, _gateway());
      await _tap(tester, find.text('Kofi Mensah'));
      expect(find.byKey(const ValueKey('contact-call-0')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('contact-send-in-chat')),
        findsOneWidget,
      );
      expect(find.text('Edit contact'), findsOneWidget);
      expect(find.text('Remove from this plan'), findsOneWidget);
    },
  );

  testWidgets('Send in chat sends the card to this couple and says where', (
    tester,
  ) async {
    final sent = _Sent();
    await _pump(tester, _gateway(), sent: sent);
    await _tap(tester, find.text('Kofi Mensah'));
    await _tap(tester, find.byKey(const ValueKey('contact-send-in-chat')));
    expect(sent.calls.single.$1, 'r1');
    expect(sent.calls.single.$2.name, 'Kofi Mensah');
    expect(sent.calls.single.$2.phones, ['+233 24 123 4567']);
    expect(find.text('Kofi Mensah was sent to Ama & Kofi.'), findsOneWidget);
  });

  testWidgets('Send in chat with no chat to send in says so', (tester) async {
    final sent = _Sent()..ok = false;
    await _pump(tester, _gateway(), sent: sent);
    await _tap(tester, find.text('Kofi Mensah'));
    await _tap(tester, find.byKey(const ValueKey('contact-send-in-chat')));
    expect(find.textContaining('the contact wasn’t sent'), findsOneWidget);
  });

  testWidgets('contact sharing off: no Send in chat', (tester) async {
    await _pump(tester, _gateway(), sendEnabled: false);
    await _tap(tester, find.text('Kofi Mensah'));
    expect(find.byKey(const ValueKey('contact-send-in-chat')), findsNothing);
    expect(find.text('Edit contact'), findsOneWidget);
  });

  testWidgets(
    'edit: the form opens filled and Save sends the new card at its version',
    (tester) async {
      final g = _gateway();
      await _pump(tester, g);
      await _tap(tester, find.text('Kofi Mensah'));
      await _tap(tester, find.text('Edit contact'));
      expect(
        find.text('Edit contact'),
        findsOneWidget,
        reason: 'the form title',
      );
      await tester.enterText(_field('contact-form-role'), 'Head caterer');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save').last);
      final call = g.callsTo('save_planning_rich_item').single;
      expect(call['p_id'], 'k1');
      expect(call['p_version'], 1);
      expect((call['p_fields'] as Map)['contact'], {
        'name': 'Kofi Mensah',
        'role': 'Head caterer',
        'phones': ['+233 24 123 4567'],
        'emails': ['kofi@example.com'],
      });
      expect(find.text('Head caterer'), findsOneWidget);
    },
  );

  testWidgets('remove from the sheet, then Undo brings it back', (
    tester,
  ) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tap(tester, find.text('Kofi Mensah'));
    await _tap(tester, find.text('Remove from this plan'));
    expect(g.callsTo('delete_planning_block_item').single, {'p_id': 'k1'});
    expect(find.text('Kofi Mensah'), findsNothing);
    expect(find.text('Removed Kofi Mensah'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(g.callsTo('restore_planning_block_item').single, {'p_id': 'k1'});
    expect(find.text('Kofi Mensah'), findsOneWidget);
  });

  testWidgets('swipe right removes, as everywhere in Planning', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await tester.drag(
      find.byKey(const ValueKey('contact-item-e1')),
      const Offset(600, 0),
    );
    await tester.pumpAndSettle();
    expect(g.callsTo('delete_planning_block_item').single, {'p_id': 'e1'});
    expect(find.text('Esi Owusu'), findsNothing);
  });

  testWidgets('Move up moves a contact first; the first has no Move up', (
    tester,
  ) async {
    final g = _gateway();
    await _pump(tester, g);
    List<String> actions(String label) => [
      for (final i
          in tester
                  .getSemantics(find.bySemanticsLabel(label))
                  .getSemanticsData()
                  .customSemanticsActionIds ??
              const <int>[])
        CustomSemanticsAction.getAction(i)!.label!,
    ];
    expect(actions('Kofi Mensah, Caterer'), ['Move down']);
    expect(actions('Esi Owusu'), ['Move up']);
    final node = tester.getSemantics(find.bySemanticsLabel('Esi Owusu'));
    final id = node.getSemanticsData().customSemanticsActionIds!.firstWhere(
      (i) => CustomSemanticsAction.getAction(i)!.label == 'Move up',
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Esi Owusu'),
      SemanticsAction.customAction,
      args: id,
    );
    await tester.pumpAndSettle();
    expect(g.callsTo('move_planning_block_item').single, {
      'p_id': 'e1',
      'p_after_id': null,
    });
  });

  testWidgets('Insert: Contacts adds a Contacts block', (tester) async {
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: const []),
      'add_planning_block':
          (p) => fakeBlockJson(
            id: p['p_id'] as String,
            type: p['p_block_type'] as String,
            payload: const {},
          ),
    });
    await _pump(tester, g);
    await tester.tap(find.text('Insert'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Contacts'));
    expect(g.callsTo('add_planning_block').single['p_block_type'], 'contacts');
    expect(find.text(AppLocalizationsEn().planning_contactsEmpty), findsOneWidget);
  });
}
