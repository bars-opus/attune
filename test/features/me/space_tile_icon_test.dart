// Owner 2026-12-16: Your space's grid tiles drop the tinted circle; the icon
// stands alone, larger, in its tile's colour. The loading tile matches.
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester t, List<Widget> tiles) => t.pumpWidget(
  ScreenUtilInit(
    designSize: const Size(390, 844),
    builder:
        (_, __) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: SpaceGrid(children: tiles)),
          ),
        ),
  ),
);

bool _isCircle(Widget w) =>
    (w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).shape == BoxShape.circle) ||
    (w is SchimmerSkeleton && w.shape == BoxShape.circle);

void main() {
  testWidgets('a tile shows its icon alone, larger, in its colour', (t) async {
    await _pump(t, [
      SpaceRow(
        title: 'Journal',
        subtitle: '',
        icon: Icons.edit_note,
        tone: 'violet',
        onTap: () {},
      ),
      SpaceRow(
        title: 'Quizzes',
        subtitle: '',
        icon: Icons.psychology_outlined,
        tone: 'green',
        onTap: () {},
      ),
    ]);
    expect(find.byWidgetPredicate(_isCircle), findsNothing);
    final icon = t.widget<Icon>(find.byIcon(Icons.edit_note));
    expect(icon.size, 36);
    final context = t.element(find.byIcon(Icons.edit_note));
    expect(icon.color, planningCategoryFill(context, 'violet'));
  });

  testWidgets('the loading tile has no circle either', (t) async {
    await _pump(t, const [SpaceTileSkeleton(), SpaceTileSkeleton()]);
    expect(find.byWidgetPredicate(_isCircle), findsNothing);
  });

  testWidgets('a tile reads larger: title 16, line 14', (t) async {
    await _pump(t, [
      SpaceRow(
        title: 'Journal',
        subtitle: 'Your private notes',
        icon: Icons.edit_note,
        tone: 'violet',
        onTap: () {},
      ),
      SpaceRow(
        title: 'Quizzes',
        subtitle: 'Know yourself',
        icon: Icons.psychology_outlined,
        tone: 'green',
        onTap: () {},
      ),
    ]);
    final theme = Theme.of(t.element(find.text('Journal')));
    expect(
      t.widget<Text>(find.text('Journal')).style?.fontSize,
      theme.textTheme.titleMedium!.fontSize,
    );
    expect(
      t.widget<Text>(find.text('Your private notes')).style?.fontSize,
      theme.textTheme.bodyMedium!.fontSize,
    );
  });
}
