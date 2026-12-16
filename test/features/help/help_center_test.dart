// Owner 2026-12-01: Settings -> Help. Topics reuse the guides' own answers,
// search finds them, and a person is one tap away.
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/app/routing/sign_in_redirect.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/utils/constants.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/features/help/data/help_topics.dart';
import 'package:attune/features/help/presentation/help_center_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'dart:io';
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


class _Launcher extends UrlLauncherPlatform {
  final launched = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

Future<void> _pump(
  WidgetTester tester, {
  Set<String> flags = const {},
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentationFlagsProvider.overrideWith((ref) async => flags),
      ],
      child: ScreenUtilConfig.builder(
        builder:
            (_) => MaterialApp(
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder:
                  (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(textScale)),
                    child: child!,
                  ),
              home: const HelpCenterScreen(),
            ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a topic opens its questions; a question opens its answer', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Signing in'));
    await tester.pumpAndSettle();
    const answer = 'When the countdown ends';
    await tester.tap(find.text("My code hasn't arrived"));
    await tester.pumpAndSettle();
    expect(find.textContaining(answer), findsOneWidget);
    expect(find.text('Still need help?'), findsOneWidget);
  });

  testWidgets('search finds answers in every topic; nothing says so', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'code arrived');
    await tester.pumpAndSettle();
    expect(find.text("My code hasn't arrived"), findsOneWidget);
    // Words only in a guide's own FAQs.
    await tester.enterText(find.byType(TextField), 'end-to-end encrypted');
    await tester.pumpAndSettle();
    expect(find.text('Is my chat end-to-end encrypted?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No answers for that'), findsOneWidget);
    expect(find.text('Still need help?'), findsOneWidget);
  });

  testWidgets('Dating only while its guide is listed', (tester) async {
    await _pump(tester);
    expect(find.text('Dating'), findsNothing);
    await tester.enterText(find.byType(TextField), 'swiping');
    await tester.pumpAndSettle();
    expect(find.text('Is Dating a swiping app?'), findsNothing);
  });

  testWidgets('Still need help? emails support with the version only', (
    tester,
  ) async {
    final launcher = _Launcher();
    final original = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    await _pump(tester);
    await tester.tap(find.text('Signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Still need help?'));
    await tester.pumpAndSettle();
    final uri = Uri.parse(launcher.launched.single);
    expect(uri.path, AppConstants.supportEmail);
    expect(launcher.launched.single, isNot(contains('+')));
    expect(uri.queryParameters['subject'], 'Help with Attune: Signing in');
    expect(
      uri.queryParameters['body'],
      contains('Attune ${AppConstants.appVersion}'),
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits and meets the guidelines at text $scale', (tester) async {
      await _pump(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(find.text('Signing in'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  test('every guide a topic names exists, and ids never clash', () {
    for (final topic in helpTopicsOf(_l10n)) {
      for (final id in topic.guides) {
        expect(
          DocumentationRegistry.getById(id),
          isNotNull,
          reason: '${topic.id} -> $id',
        );
      }
    }
    expect({for (final t in helpTopicsOf(_l10n)) t.id}, hasLength(helpTopicsOf(_l10n).length));
  });

  test('Help opens signed out and while the gate is owed', () {
    final out = RoutingNotifier(flowV2: true, currentUserId: () => null);
    expect(appRedirect(out, RouteNames.help), isNull);
    // Feedback goes with an account.
    expect(appRedirect(out, RouteNames.feedback), isNotNull);
  });

  test('the version shown is the one built', () {
    final built =
        RegExp(
          r'^version: ([\d.]+)',
          multiLine: true,
        ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(AppConstants.appVersion, built);
  });
}
