// "I got it" (owner 2026-12-07): a wisher can mark their own wish as got
// (bought it themselves), with petals; "Not yet" undoes it. The partner
// sees "Ama got this" and can't get it; a partner who had claimed it is
// told privately. Ours — to sort: "We got it". Got wishes sit at the
// bottom of their section. Ama (u-a) is signed in; Kofi (u-b) is the
// partner.
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_wishlist_model_test.dart'
    show ideaJson, wishJson, wishlistBlockJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _bloom = ValueKey('petal-bloom');

FakePlanningGateway _gateway(
  List<Map<String, dynamic>> wishes, {
  List<Map<String, dynamic>> notices = const [],
  int gifts = 0,
}) => FakePlanningGateway({
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        seedKey: 'wishlist',
        blocks: [
          wishlistBlockJson(items: wishes, notices: notices, gifts: gifts),
        ],
      ),
  'set_planning_wish_got': (p) {
    final w = wishes.firstWhere((w) => w['id'] == p['p_id']);
    final on = p['p_on'] == true;
    return {
      ...w,
      'wish_got_self': on,
      'wish_given_at': on ? '2026-12-07T10:00:00Z' : null,
      'version': (w['version'] as int) + 1,
    };
  },
  'get_planning_entry_computed': (_) => [],
});

Future<FakeHaptics> _pump(
  WidgetTester t,
  FakePlanningGateway g, {
  bool quiet = false,
}) async {
  final haptics = FakeHaptics();
  await t.pumpWidget(
    planningTestApp(
      g,
      _screen,
      workspaceR2: true,
      overrides: [
        hapticsProvider.overrideWithValue(haptics),
        isQuietProvider.overrideWith((ref) => quiet),
      ],
    ),
  );
  await t.pumpAndSettle();
  return haptics;
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pump();
}

double _dy(WidgetTester t, String text) => t.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('I got it: sent, Got it shows, petals and a light tap', (
    t,
  ) async {
    final g = _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')]);
    final haptics = await _pump(t, g);
    await _tap(t, find.text('I got it'));
    expect(find.byKey(_bloom), findsOneWidget, reason: 'petals at once');
    await t.pumpAndSettle();
    expect(g.callsTo('set_planning_wish_got').single, {
      'p_id': 'w1',
      'p_on': true,
    });
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('I got it'), findsNothing);
    expect(haptics.lightCount, 1);
  });

  testWidgets('quiet for a while: got, but no petals', (t) async {
    final g = _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')]);
    await _pump(t, g, quiet: true);
    await _tap(t, find.text('I got it'));
    expect(find.byKey(_bloom), findsNothing);
    await t.pumpAndSettle();
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('Not yet, in the wish menu, undoes it', (t) async {
    final g = _gateway([
      wishJson(
        id: 'w1',
        text: 'Lamp',
        owner: 'u-a',
        givenAt: '2026-12-07T10:00:00Z',
        gotSelf: true,
      ),
    ]);
    await _pump(t, g);
    await _tap(t, find.byTooltip('Wish options'));
    await t.pumpAndSettle();
    await t.tap(find.text('Not yet'));
    await t.pumpAndSettle();
    expect(g.callsTo('set_planning_wish_got').single, {
      'p_id': 'w1',
      'p_on': false,
    });
    expect(find.text('I got it'), findsOneWidget);
  });

  testWidgets('a gift Kofi gave still reads Received, with no Not yet', (
    t,
  ) async {
    await _pump(
      t,
      _gateway([
        wishJson(
          id: 'w1',
          text: 'Lamp',
          owner: 'u-a',
          givenAt: '2026-12-07T10:00:00Z',
        ),
      ]),
    );
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('I got it'), findsNothing);
    await _tap(t, find.byTooltip('Wish options'));
    await t.pumpAndSettle();
    expect(find.text('Not yet'), findsNothing);
  });

  testWidgets("Kofi's own got wish: Kofi got this, nothing to get", (t) async {
    await _pump(
      t,
      _gateway([
        wishJson(
          id: 'w2',
          text: 'Watch',
          owner: 'u-b',
          givenAt: '2026-12-07T10:00:00Z',
          gotSelf: true,
        ),
      ]),
    );
    expect(find.text('Kofi got this'), findsOneWidget);
    expect(find.text("I'll get this"), findsNothing);
    expect(find.text('Given'), findsNothing);
  });

  testWidgets('the private notice says Kofi got it, no need to get it', (
    t,
  ) async {
    await _pump(
      t,
      _gateway(
        [],
        notices: [
          {
            'id': 'n1',
            'wisher': 'u-b',
            'text': 'Hat',
            'kind': 'got',
            'created_at': '2026-12-07T09:00:00Z',
          },
        ],
      ),
    );
    expect(find.text("Kofi got 'Hat' — no need to get it."), findsOneWidget);
  });

  testWidgets('Ours — to sort: We got it', (t) async {
    final g = _gateway([wishJson(id: 'w0', text: 'Rug', owner: null)]);
    await _pump(t, g);
    await _tap(t, find.text('We got it'));
    await t.pumpAndSettle();
    expect(g.callsTo('set_planning_wish_got').single['p_id'], 'w0');
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('got wishes sit at the bottom of their section', (t) async {
    await _pump(
      t,
      _gateway([
        wishJson(
          id: 'w1',
          text: 'Lamp',
          owner: 'u-a',
          givenAt: '2026-12-07T10:00:00Z',
          gotSelf: true,
        ),
        wishJson(id: 'w2', text: 'Mug', owner: 'u-a'),
      ]),
    );
    expect(_dy(t, 'Mug'), lessThan(_dy(t, 'Lamp')));
  });

  // Owner 2026-12-07: not yet got reads as an empty radio circle; got, a
  // filled check.
  testWidgets('I got it and We got it show an empty circle, Got it a check', (
    t,
  ) async {
    await _pump(
      t,
      _gateway([
        wishJson(id: 'w0', text: 'Rug', owner: null),
        wishJson(id: 'w1', text: 'Lamp', owner: 'u-a'),
        wishJson(
          id: 'w2',
          text: 'Mug',
          owner: 'u-a',
          givenAt: '2026-12-07T10:00:00Z',
          gotSelf: true,
        ),
      ]),
    );
    for (final label in ['I got it', 'We got it']) {
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(label),
            // TextButton.icon builds a TextButton subclass.
            matching: find.byWidgetPredicate((w) => w is TextButton),
          ),
          matching: find.byIcon(Icons.radio_button_unchecked_rounded),
        ),
        findsOneWidget,
        reason: label,
      );
    }
    expect(
      find.byIcon(Icons.check_circle_rounded),
      findsOneWidget,
      reason: 'Got it',
    );
  });

  testWidgets('a divider under Add a wish, before Ideas', (t) async {
    await _pump(t, _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')]));
    final line = find.byKey(const ValueKey('wish-add-divider'));
    expect(line, findsOneWidget);
    final y = t.getTopLeft(line).dy;
    expect(y, greaterThan(_dy(t, 'Add a wish')));
    expect(y, lessThan(_dy(t, 'Ideas for Kofi')));
  });

  // Owner 2026-12-08: Ideas' private header is the app's semantic container.
  testWidgets('Ideas for Kofi sits in a semantic container, private', (
    t,
  ) async {
    await _pump(t, _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')]));
    final box = find.ancestor(
      of: find.text('Ideas for Kofi'),
      matching: find.byType(SemanticContainerWidget),
    );
    expect(box, findsOneWidget);
    expect(
      find.descendant(of: box, matching: find.text('Only you can see this.')),
      findsOneWidget,
    );
  });

  testWidgets('a divider under Add an idea, before Your gifts for Kofi', (
    t,
  ) async {
    await _pump(
      t,
      _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')], gifts: 5000),
    );
    final line = find.byKey(const ValueKey('wish-gifts-divider'));
    expect(line, findsOneWidget);
    final y = t.getTopLeft(line).dy;
    expect(y, greaterThan(_dy(t, 'Add an idea')));
    expect(
      y,
      lessThan(t.getTopLeft(find.textContaining('Your gifts for Kofi')).dy),
    );
  });

  testWidgets('no gifts yet: no line at the foot', (t) async {
    await _pump(t, _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')]));
    expect(find.byKey(const ValueKey('wish-gifts-divider')), findsNothing);
  });

  // Owner 2026-12-08: the link and I got it share one line, at both ends,
  // and that line runs under the wish's menu, the card's full width.
  testWidgets('link and I got it on one line, at both ends, full width', (
    t,
  ) async {
    await _pump(
      t,
      _gateway([
        wishJson(
          id: 'w1',
          text: 'Lamp',
          owner: 'u-a',
          url: 'https://shop.example/lamp',
        ),
      ]),
    );
    final link = find.text('shop.example');
    final got = find.ancestor(
      of: find.text('I got it'),
      matching: find.byWidgetPredicate((w) => w is TextButton),
    );
    final menu = find.byTooltip('Wish options');
    expect(
      (t.getCenter(link).dy - t.getCenter(got).dy).abs(),
      lessThan(4),
      reason: 'same line',
    );
    expect(t.getTopLeft(link).dx, lessThan(t.getTopLeft(got).dx));
    expect(
      t.getTopRight(got).dx,
      greaterThan(t.getTopLeft(menu).dx),
      reason: 'runs under the menu, to the end',
    );
  });

  testWidgets('more room between Add a wish and Ideas', (t) async {
    await _pump(t, _gateway([wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')]));
    final line = t.getBottomLeft(
      find.byKey(const ValueKey('wish-add-divider')),
    );
    final box = t.getTopLeft(find.byKey(const ValueKey('wish-ideas-header')));
    expect(box.dy - line.dy, greaterThanOrEqualTo(Spacing.lg));
  });

  // Owner 2026-12-08: no line right under the Ideas box; lines between
  // ideas and after the last stay.
  testWidgets('no divider right under Ideas for Kofi', (t) async {
    await _pump(
      t,
      FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              seedKey: 'wishlist',
              blocks: [
                wishlistBlockJson(
                  ideas: [ideaJson(id: 'd1'), ideaJson(id: 'd2', text: 'Hat')],
                ),
              ],
            ),
      }),
    );
    int lines(String id) =>
        find
            .descendant(
              of: find.byKey(ValueKey('idea-$id')),
              matching: find.byType(AppDivider),
            )
            .evaluate()
            .length;
    expect(lines('d1'), 0, reason: 'first idea: no line above');
    expect(lines('d2'), 2, reason: 'between, and after the last');
  });
}
