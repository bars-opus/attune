import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _page(String name) => Builder(
  builder:
      (context) => Scaffold(
        appBar: CircleAppBar(
          
          
          title: Text(name),
        ),
        body: TextButton(
          onPressed:
              () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => _page('second')),
              ),
          child: const Text('open'),
        ),
      ),
);

void main() {
  testWidgets('a round back arrow only where there is somewhere to go back', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: _page('first')));
    expect(find.byType(CircleIconButton), findsNothing);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
    expect(tester.getSize(find.byType(CircleIconButton)), const Size.square(48));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);
  });
}
