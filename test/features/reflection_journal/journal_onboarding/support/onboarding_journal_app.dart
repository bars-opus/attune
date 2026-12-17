// Journal onboarding Spec 3: the personal journal on fakes, opened from a
// home screen (so leaving it can be seen), with the quiz routes it may
// open standing in as plain text.
import 'dart:async';
import 'dart:typed_data';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/planning/presentation/widgets/photo_block_view.dart'
    show planningPhotoPickerProvider;
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/screens/reflection_journal_screen.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_journal.dart';
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

/// Who is signed in; tests change it to switch accounts.
final testAccountProvider = StateProvider<String?>((_) => fakeJournalUser);

class OnboardingJournal {
  OnboardingJournal(this.router, this.prefs, this.container, this.quizReads);

  final GoRouter router;
  final SharedPreferences prefs;
  final ProviderContainer container;

  /// How many times the quizzes were read.
  final List<int> quizReads;

  String get location =>
      router.routerDelegate.currentConfiguration.uri.toString();
}

Future<OnboardingJournal> pumpOnboardingJournal(
  WidgetTester t, {
  required FakeJournalRepository repo,
  FutureOr<bool> Function()? flag,
  Map<String, Object> prefsValues = const {},
  Future<Map<String, QuizCompletionStatus>> Function()? quizzes,
  bool signedOff = true,
  double textScale = 1.0,
  bool openJournal = true,
  bool journalFirst = false,
  String account = fakeJournalUser,
  SharedPreferences Function(SharedPreferences prefs)? wrapPrefs,
}) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  final quizReads = <int>[0];

  final router = GoRouter(
    initialLocation: journalFirst ? '/reflectionJournal' : '/',
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, _) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.pushNamed('reflectionJournal'),
                  child: const Text('Open journal'),
                ),
              ),
            ),
      ),
      GoRoute(
        path: '/reflectionJournal',
        name: 'reflectionJournal',
        builder: (_, __) => const ReflectionJournalScreen(),
      ),
      GoRoute(
        path: '/journalEntry',
        name: 'journalEntry',
        builder: (_, s) {
          final a = s.extra! as JournalEntryArgs;
          return JournalEntryScreen(
            entryId: a.entryId,
            isNew: a.isNew,
            prompt: a.prompt,
          );
        },
      ),
      GoRoute(
        path: '/safety-resources',
        builder: (_, __) => const Text('Support resources screen'),
      ),
      GoRoute(
        path: '/loveLanguageQuiz',
        name: 'loveLanguageQuiz',
        builder: (_, __) => const _Stub('Loving quiz screen'),
      ),
      GoRoute(
        path: '/loveLanguageResult',
        name: 'loveLanguageResult',
        builder:
            (_, s) => _Stub(
              'Loving result screen: '
              '${(s.extra! as LoveLanguageResult).summaryFor(AppLocalizationsEn())}',
            ),
      ),
      GoRoute(
        path: '/quizEntry',
        name: 'quizEntry',
        builder: (_, s) => _Stub('Quiz entry screen: ${s.extra}'),
      ),
      GoRoute(
        path: '/attachmentQuizResult',
        name: 'attachmentQuizResult',
        builder: (_, s) {
          final args = s.extra! as ({AttachmentResult result, String quizType});
          return _Stub(
            'Attachment result screen: ${args.result.displayName}, '
            '${args.quizType}, ${attachmentPoeticDescription(AppLocalizationsEn(), args.result.resultType).length}',
          );
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          wrapPrefs?.call(prefs) ?? prefs,
        ),
        testAccountProvider.overrideWith((_) => account),
        journalAccountProvider.overrideWith(
          (ref) => ref.watch(testAccountProvider),
        ),
        journalOnboardingEnabledProvider.overrideWith(
          (ref) => (flag ?? () => true)(),
        ),
        reflectionJournalRepositoryProvider.overrideWithValue(repo),
        journalMediaGatewayProvider.overrideWithValue(FakeJournalMedia()),
        journalPhotoUrlProvider.overrideWith(
          (ref, path) => Future<String>.error('no network in tests'),
        ),
        planningPhotoPickerProvider.overrideWithValue(
          (ImageSource source, int limit) async => (
            photos: <Uint8List>[],
            rejected: 0,
          ),
        ),
        userQuizzesStatusProvider.overrideWith((ref) {
          quizReads[0]++;
          return (quizzes ?? () async => <String, QuizCompletionStatus>{})();
        }),
        quizClinicalSignoffProvider.overrideWith((ref) async => signedOff),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder:
                  (context, child) => MediaQuery.withClampedTextScaling(
                    maxScaleFactor: textScale,
                    child: child!,
                  ),
            ),
      ),
    ),
  );
  await t.pumpAndSettle();
  final container = ProviderScope.containerOf(
    t.element(find.byType(MaterialApp)),
  );
  if (openJournal && !journalFirst) {
    await t.tap(find.text('Open journal'));
    await t.pumpAndSettle();
  }
  return OnboardingJournal(router, prefs, container, quizReads);
}

class _Stub extends StatelessWidget {
  const _Stub(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(), body: Center(child: Text(text)));
}

/// Device storage whose string writes wait for [gate] (a slow disk) and
/// then fail when [fail] is set; everything else is [_real]'s.
class TestPrefs implements SharedPreferences {
  TestPrefs(this._real, {this.gate, this.fail = false});

  final SharedPreferences _real;
  Completer<void>? gate;
  bool fail;

  @override
  Future<bool> setString(String key, String value) async {
    await gate?.future;
    if (fail) throw Exception('disk full');
    return _real.setString(key, value);
  }

  @override
  String? getString(String key) => _real.getString(key);
  @override
  bool? getBool(String key) => _real.getBool(key);
  @override
  int? getInt(String key) => _real.getInt(key);
  @override
  double? getDouble(String key) => _real.getDouble(key);
  @override
  List<String>? getStringList(String key) => _real.getStringList(key);
  @override
  Object? get(String key) => _real.get(key);
  @override
  bool containsKey(String key) => _real.containsKey(key);
  @override
  Set<String> getKeys() => _real.getKeys();
  @override
  Future<bool> setBool(String key, bool value) => _real.setBool(key, value);
  @override
  Future<bool> setInt(String key, int value) => _real.setInt(key, value);
  @override
  Future<bool> setDouble(String key, double value) =>
      _real.setDouble(key, value);
  @override
  Future<bool> setStringList(String key, List<String> value) =>
      _real.setStringList(key, value);
  @override
  Future<bool> remove(String key) => _real.remove(key);
  @override
  Future<bool> clear() => _real.clear();
  @override
  Future<void> reload() => _real.reload();
  @override
  // ignore: deprecated_member_use
  Future<bool> commit() => _real.commit();
}
