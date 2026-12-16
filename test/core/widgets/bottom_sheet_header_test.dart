import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_text_button.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: home),
    );

void main() {
  testWidgets('Done runs the given action instead of closing', (tester) async {
    var done = 0;
    await tester.pumpWidget(_app(Scaffold(body: BottomSheetHeader(title: 'Row 1', onPressed: () => done++))));
    await tester.tap(find.text('Done'));
    expect(done, 1);
  });

  testWidgets('without an action, a round close on the left closes the sheet (owner 2026-12-07)', (tester) async {
    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showModalBottomSheet<void>(context: context, builder: (_) => const BottomSheetHeader(title: 'Poll')),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Poll'), findsOneWidget);
    expect(find.text('Done'), findsNothing, reason: 'nothing to finish, so no Done');
    final close = find.byTooltip('Close');
    expect(tester.getCenter(close).dx, lessThan(tester.getCenter(find.text('Poll')).dx), reason: 'before the title');
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.text('Poll'), findsNothing);
  });

  testWidgets("a sheet that saves can say so: the button's word is up to the caller, Done by default", (tester) async {
    var saved = 0;
    await tester.pumpWidget(_app(Scaffold(
      body: Column(children: [
        BottomSheetHeader(title: 'Row 1', actionLabel: 'Save', onPressed: () => saved++),
        const BottomSheetHeader(title: 'Poll'),
      ]),
    )));
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Done'), findsNothing, reason: 'a plain header closes with the round close');
    expect(find.byTooltip('Close'), findsOneWidget);
    await tester.tap(find.text('Save'));
    expect(saved, 1);
  });

  testWidgets('every header action is the round white pill: Done, and Save too (owner 2026-12-06)', (tester) async {
    await tester.pumpWidget(_app(Scaffold(
      body: Column(children: [
        BottomSheetHeader(title: 'Row 1', actionLabel: 'Save', onPressed: () {}),
        BottomSheetHeader(title: 'Poll', onPressed: () {}),
      ]),
    )));
    expect(find.widgetWithText(PillTextButton, 'Done'), findsOneWidget);
    expect(find.widgetWithText(AppTextButton, 'Done'), findsNothing);
    expect(find.widgetWithText(PillTextButton, 'Save'), findsOneWidget);
    expect(find.byType(AppTextButton), findsNothing);
  });

  testWidgets('close: true makes any header a close that runs its action', (tester) async {
    var closed = 0;
    await tester.pumpWidget(_app(Scaffold(body: BottomSheetHeader(title: 'Surprise us', close: true, onPressed: () => closed++))));
    expect(find.byType(PillTextButton), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    expect(closed, 1);
  });

  testWidgets('no button at all stays no button (a list of choices)', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: BottomSheetHeader(title: 'Pick', showAction: false))));
    expect(find.byTooltip('Close'), findsNothing);
    expect(find.byType(PillTextButton), findsNothing);
  });

  testWidgets('the close sits on the edge, in line with the content under it', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          BottomSheetHeader(title: 'Idea'),
          SizedBox(key: ValueKey('content'), height: 20),
        ]),
      ),
    )));
    expect(
      tester.getTopLeft(find.byTooltip('Close')).dx,
      tester.getTopLeft(find.byKey(const ValueKey('content'))).dx,
    );
  });

  testWidgets('with the close, a trailing button sits on the right (location picker 2026-12-11)', (tester) async {
    var refreshed = 0;
    await tester.pumpWidget(_app(Scaffold(
      body: BottomSheetHeader(
        title: 'Send location',
        close: true,
        trailing: IconButton(tooltip: 'Refresh', onPressed: () => refreshed++, icon: const Icon(Icons.refresh)),
      ),
    )));
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(tester.getCenter(find.byTooltip('Refresh')).dx, greaterThan(tester.getCenter(find.text('Send location')).dx));
    await tester.tap(find.byTooltip('Refresh'));
    expect(refreshed, 1);
  });
}
