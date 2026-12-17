import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_rules_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../support/en.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The rules sheet (Spec §8.5): eight short entries, each with a small
/// picture that a screen reader skips; Why? opens it at one entry, scrolled
/// to and marked.
void main() {
  setUpAll(loadGameTestFonts);

  Future<void> open(
    WidgetTester tester, {
    String? openAt,
    Size size = phone,
  }) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Scaffold(
          body: Builder(
            builder:
                (context) => Center(
                  child: TextButton(
                    onPressed: () => showPoolRules(context, openAt: openAt),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the sheet has eight entries, in order, with their words', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(PoolRulesSheet), findsOneWidget);
    expect(find.text(PoolStrings.rulesTitle(en)), findsOneWidget);
    expect(PoolStrings.rules(en), hasLength(8));
    double? above;
    for (final rule in PoolStrings.rules(en)) {
      final entry = find.byKey(PoolRulesSheet.entryKey(rule.id));
      expect(entry, findsOneWidget, reason: rule.id);
      expect(
        find.descendant(of: entry, matching: find.text(rule.title)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: entry, matching: find.text(rule.body)),
        findsOneWidget,
      );
      final top = tester.getTopLeft(entry).dy;
      if (above != null) expect(top, greaterThan(above));
      above = top;
      expect(
        tester
            .widget<PoolRuleEntry>(
              find.descendant(of: entry, matching: find.byType(PoolRuleEntry)),
            )
            .marked,
        isFalse,
      );
    }
  });

  testWidgets('its pictures are excluded from semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    for (final rule in PoolStrings.rules(en)) {
      final picture = find.byKey(PoolRulesSheet.pictureKey(rule.id));
      expect(picture, findsOneWidget, reason: rule.id);
      expect(
        find.ancestor(of: picture, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
        reason: rule.id,
      );
    }
    // The words are still read.
    expect(
      find.bySemanticsLabel(
        RegExp(RegExp.escape(PoolStrings.rules(en).first.title)),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });

  testWidgets('it fits 320×568 by scrolling to the last entry', (tester) async {
    const small = Size(320, 568);
    await open(tester, size: small);
    expect(tester.takeException(), isNull);
    final last = find.byKey(PoolRulesSheet.entryKey(PoolStrings.rules(en).last.id));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    final rect = tester.getRect(last);
    expect(rect.right, lessThanOrEqualTo(320));
    expect(rect.bottom, lessThanOrEqualTo(568));
    final gotIt = tester.getRect(find.text(GameStrings.gotIt));
    expect(gotIt.bottom, lessThanOrEqualTo(568));
    expect(tester.takeException(), isNull);
  });

  for (final (code, id) in [
    ('scratch', 'in_hand'),
    ('soft_break', 'break'),
    ('no_contact', 'fouls'),
    ('eight', 'eight'),
  ]) {
    testWidgets('opened at $code, the $id entry is in view and marked', (
      tester,
    ) async {
      await open(tester, openAt: code, size: const Size(320, 568));
      final entry = find.byKey(PoolRulesSheet.entryKey(id));
      final rect = tester.getRect(entry);
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.top, lessThan(568 - 48), reason: 'its title is on screen');
      for (final rule in PoolStrings.rules(en)) {
        expect(
          tester
              .widget<PoolRuleEntry>(
                find.descendant(
                  of: find.byKey(PoolRulesSheet.entryKey(rule.id)),
                  matching: find.byType(PoolRuleEntry),
                ),
              )
              .marked,
          rule.id == id,
          reason: rule.id,
        );
      }
    });
  }

  testWidgets('the marked entry says so to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, openAt: 'scratch');
    final node = tester.getSemantics(
      find.descendant(
        of: find.byKey(PoolRulesSheet.entryKey('in_hand')),
        matching: find.byType(PoolRuleEntry),
      ),
    );
    expect(node.hasFlag(SemanticsFlag.isSelected), isTrue);
    semantics.dispose();
  });
}
