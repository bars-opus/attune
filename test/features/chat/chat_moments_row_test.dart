import 'package:attune/features/chat/presentation/widgets/chat_moments_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester t, List<ChatMoment> moments) => t.pumpWidget(
  MaterialApp(home: Scaffold(body: ChatMomentsRow(moments: moments))),
);

void main() {
  testWidgets('each moment is a labelled tile that runs its action', (t) async {
    final taps = <String>[];
    await _pump(t, [
      ChatMoment(
        id: 'win',
        title: 'Share a win',
        icon: Icons.emoji_events_outlined,
        onTap: () => taps.add('win'),
      ),
      ChatMoment(
        id: 'hard_moment',
        title: 'In a hard moment',
        icon: Icons.self_improvement_outlined,
        onTap: () => taps.add('hard'),
      ),
    ]);
    expect(find.text('Share a win'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('chat-moment-hard_moment')));
    expect(taps, ['hard']);
  });

  testWidgets('no moments: nothing at all, no empty row', (t) async {
    await _pump(t, const []);
    expect(find.byType(InkWell), findsNothing);
    expect(t.getSize(find.byType(ChatMomentsRow)), Size.zero);
  });

  testWidgets('a screen reader hears each one as a button', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, [
      ChatMoment(
        id: 'noticed',
        title: 'I noticed…',
        icon: Icons.eco_outlined,
        onTap: () {},
      ),
    ]);
    expect(
      t.getSemantics(find.byKey(const ValueKey('chat-moment-noticed'))),
      matchesSemantics(
        label: 'I noticed…',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('large text: tiles wrap instead of overflowing', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(2),
        ),
        child: MaterialApp(
          home: Scaffold(
            body: ChatMomentsRow(
              moments: [
                for (final id in ['a', 'b', 'c', 'd', 'e'])
                  ChatMoment(
                    id: id,
                    title: 'Ask for support',
                    icon: Icons.favorite,
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
  });
}
