// The To-dos screen's tab bar (owner 2026-12-04): never squeezed. Every
// tab keeps its full label and icon, the bar scrolls, and a tapped tab
// scrolls into view. Real Roboto metrics: flutter_test's Ahem font draws
// square glyphs far wider than a phone's.
import 'dart:io';

import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    final f = File('$root/bin/cache/artifacts/material_fonts/Roboto-$w.ttf');
    if (f.existsSync()) {
      loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
  }
  await loader.load();
}

FakePlanningGateway _gateway({bool oldServer = false}) => FakePlanningGateway({
  'list_planning_todos':
      (_) => {
        'members': const [],
        'todos': [todoJson('t1', text: 'Book flights', assignedTo: 'u-a')],
        'truncated': false,
      },
  'list_planning_done_todos':
      (_) =>
          oldServer
              ? throw PostgrestException(message: 'nope', code: 'PGRST202')
              : {'members': const [], 'todos': const [], 'truncated': false},
});

Future<void> _pump(
  WidgetTester t,
  double width, {
  double textScale = 1,
  bool oldServer = false,
  bool r4 = false,
}) async {
  t.view.physicalSize = Size(width * 3, 900 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 900),
        textScaler: TextScaler.linear(textScale),
      ),
      child: planningTestApp(
        _gateway(oldServer: oldServer),
        const PlanningTodosScreen(relationshipId: 'r1'),
        coupleName: 'The Mensahs',
        // The four-tab bar (Round 4 off); _six below is Round 4's.
        workspaceR4: r4,
      ),
    ),
  );
  await t.pumpAndSettle();
}

bool _scrollable(WidgetTester t) =>
    t.widget<TabBar>(find.byType(TabBar)).isScrollable;

void _nothingClipped(WidgetTester t, List<String> labels) {
  for (final label in labels) {
    final text = find.descendant(
      of: find.widgetWithText(Tab, label),
      matching: find.text(label),
    );
    expect(
      t.renderObject<RenderParagraph>(text).didExceedMaxLines,
      isFalse,
      reason: label,
    );
  }
}

const _four = ['Mine', 'Both of us', 'Overdue', 'Done'];
const _six = ['Mine', 'The Mensahs', 'Today', 'Upcoming', 'Overdue', 'Done'];

void main() {
  setUpAll(_loadRoboto);

  for (final width in [320.0, 390.0, 600.0]) {
    testWidgets('${width.toInt()}pt: a scrolling bar, nothing cut short', (
      t,
    ) async {
      await _pump(t, width);
      expect(_scrollable(t), isTrue);
      _nothingClipped(t, _four);
    });
  }

  testWidgets('200% text: still scrolling, nothing cut short', (t) async {
    await _pump(t, 320, textScale: 2);
    expect(_scrollable(t), isTrue);
    _nothingClipped(t, _four);
  });

  testWidgets('Round 4, 320pt at 200%: six tabs scroll, nothing cut short', (t) async {
    await _pump(t, 320, textScale: 2, r4: true);
    expect(_scrollable(t), isTrue);
    for (final label in _six) {
      final tab = find.widgetWithText(Tab, label);
      await t.ensureVisible(tab);
      await t.pumpAndSettle();
      _nothingClipped(t, [label]);
    }
  });

  testWidgets('a tab partly off screen scrolls into view when tapped', (
    t,
  ) async {
    await _pump(t, 280);
    final screen = t.view.physicalSize.width / t.view.devicePixelRatio;
    final done = find.widgetWithText(Tab, 'Done');
    expect(t.getRect(done).right, greaterThan(screen), reason: 'starts cut');
    await t.tapAt(Offset(screen - 4, t.getCenter(done).dy));
    await t.pumpAndSettle();
    expect(t.getRect(done).right, lessThanOrEqualTo(screen));
    expect(find.text('Nothing ticked off in the last 30 days.'), findsOneWidget);
  });

  testWidgets('an older server: three tabs, still scrolling', (t) async {
    await _pump(t, 390, oldServer: true);
    expect(find.widgetWithText(Tab, 'Done'), findsNothing);
    expect(_scrollable(t), isTrue);
  });
}
