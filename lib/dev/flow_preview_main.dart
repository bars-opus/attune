// DEVELOPMENT ONLY — never part of the app build (it has its own entry).
//
// The entry flow, screens 1-7, for UI work (owner 2026-11-27/28): intro,
// Welcome, then name, birth date, phone, code and terms on the app's own
// choreographed step host, with the app's route transitions. Every screen
// is the real widget; nothing is sent, saved or checked: any number gets a
// code, any 6 digits are accepted.
//
//   flutter run -t lib/dev/flow_preview_main.dart
//
// Anything that would leave the flow opens a small "the preview stops here"
// page.
import 'dart:async';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/features/auth/log_in/domain/phone_country.dart';
import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart'
    show SignUpFlow;
import 'package:attune/features/auth/sign_up/presentation/screens/start_intro_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/welcome_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/youre_in_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/birth_date_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/code_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/consent_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/name_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/notifications_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/phone_step.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart'
    show PushAskOutcome;
import 'package:flutter/cupertino.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:attune/features/onboarding/domain/home_state.dart' show AppPath;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A hot restart (or a crash relaunch) can leave the native keyboard up
  // with no field behind it; start with it down (owner 2026-11-28).
  unawaited(
    SystemChannels.textInput
        .invokeMethod<void>('TextInput.hide')
        .catchError((Object _) {}),
  );
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        routingNotifierProvider.overrideWith(
          (ref) => RoutingNotifier(
            isFirstLaunch: true,
            flowV2: true,
            currentUserId: () => null,
          ),
        ),
        // Nothing is counted either.
        metricCounterProvider.overrideWithValue(MetricCounter((key) async {})),
        // No OneSignal here: a stand-in for the system dialog.
        signUpPushAskProvider.overrideWithValue(_PreviewPushAsk()),
        signUpPushAskNeededProvider.overrideWith((ref) async => true),
      ],
      child: const _PreviewApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/start',
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/start'),
    GoRoute(path: '/start', builder: (_, __) => const StartIntroScreen()),
    // As the app's /welcome: the cross-fade and the button hero.
    GoRoute(
      path: '/welcome',
      pageBuilder:
          (_, state) => CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: WelcomeScreen.transitionDuration,
            reverseTransitionDuration: WelcomeScreen.transitionDuration,
            transitionsBuilder: WelcomeScreen.transition,
            child: WelcomeScreen(backTo: state.uri.queryParameters['back']),
          ),
    ),
    GoRoute(
      path: '/youre-in',
      pageBuilder:
          (_, state) => CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: SignUpFlow.transitionDuration,
            transitionsBuilder: SignUpFlow.transition,
            child: YoureInScreen(
              next: YoureInScreen.safeNext(state.uri.queryParameters['next']),
              path: AppPath.fromWire(state.uri.queryParameters['path']),
              name: YoureInScreen.safeName(state.extra),
            ),
          ),
    ),
    // As the app's /signup: moves like a step, heroes from Welcome.
    GoRoute(
      path: '/signup',
      pageBuilder:
          (_, state) => CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: SignUpFlow.transitionDuration,
            reverseTransitionDuration: SignUpFlow.transitionDuration,
            transitionsBuilder: SignUpFlow.transition,
            child: _StepsPreview(
              path: AppPath.fromWire(state.uri.queryParameters['path']),
              // "I already have an account": number, code, then home, as
              // the app (owner 2026-11-28).
              returning: state.uri.queryParameters['entry'] == 'returning',
            ),
          ),
    ),
  ],
  // Anything a screen tries to open lands here.
  errorBuilder: (context, state) => _StopsHere(location: state.uri.toString()),
);

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();

  @override
  Widget build(BuildContext context) {
    return ScreenUtilConfig.builder(
      builder:
          (context) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: _router,
          ),
    );
  }
}

enum _Step { name, birthDate, notifications, phone, code, consent }

/// A1-A5 as SignUpFlow hosts them: one route, the choreographed step host,
/// consent replacing the code step at once (§2.2).
class _StepsPreview extends StatefulWidget {
  const _StepsPreview({this.path, this.returning = false});

  final AppPath? path;
  final bool returning;

  @override
  State<_StepsPreview> createState() => _StepsPreviewState();
}

class _StepsPreviewState extends State<_StepsPreview> {
  late _Step _step = widget.returning ? _Step.phone : _Step.name;
  bool _forward = true;

  /// Came to the terms by "Continue as guest".
  bool _guest = false;
  String? _name;
  DateTime? _birthDate;
  String _phone = '+233501234567';
  bool _accepted = false;

  void _go(_Step step, {bool forward = true}) => setState(() {
    _step = step;
    _forward = forward;
  });

  void _back() => switch (_step) {
    _Step.name => context.go('/welcome'),
    _Step.birthDate => _go(_Step.name, forward: false),
    _Step.notifications => _go(_Step.birthDate, forward: false),
    _Step.phone =>
      widget.returning
          ? context.go('/start')
          : _go(_Step.birthDate, forward: false),
    _Step.code => _go(_Step.phone, forward: false),
    _Step.consent => null,
  };

  Completer<void>? _shown;

  Future<void> _codeDone(String code) async {
    final shown = _shown = Completer<void>();
    setState(() => _accepted = true);
    // Once the boxes have become the check, as the app.
    await shown.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    if (!mounted) return;
    // Returning: straight home (the app says "Welcome back" first).
    widget.returning ? context.go('/home') : _go(_Step.consent);
  }

  // No count on the returning way, as the app.
  Widget _withProgress(Widget step) => widget.returning ? step : FlowProgress(
    step: switch (_step) {
      _Step.name => 2,
      _Step.birthDate => 3,
      _Step.notifications => 4,
      _Step.phone => 5,
      _Step.code => 6,
      _Step.consent => 7,
    },
    total: flowProgressTotal(asksNotifications: true),
    child: step,
  );

  Widget _stepWidget() {
    final now = DateTime.now();
    return switch (_step) {
      _Step.name => NameStep(
        initialName: _name,
        path: widget.path,
        onBack: _back,
        onSubmit: (name) {
          _name = name;
          _go(_Step.birthDate);
        },
      ),
      _Step.birthDate => BirthDateStep(
        name: _name,
        path: widget.path,
        initialDate: _birthDate,
        order: BirthDateOrder.dayMonthYear,
        todayUtc: now.toUtc(),
        onBack: _back,
        onSubmit: (date) {
          _birthDate = date;
          _go(_Step.notifications);
        },
      ),
      _Step.notifications => NotificationsStep(
        path: widget.path,
        onBack: _back,
        onAsk: () async {
          await _PreviewPushAsk.dialog(context);
          if (mounted) _go(_Step.phone);
        },
        onNotNow: () => _go(_Step.phone),
      ),
      _Step.phone => PhoneStep(
        initialCountry: PhoneCountries.defaultCountry,
        onBack: _back,
        // The terms first, as the app (owner 2026-11-28).
        // New accounts only, as the app.
        onReadOpinions:
            widget.returning
                ? null
                : () {
                  _guest = true;
                  _go(_Step.consent);
                },
        onSend: (e164, _) {
          _phone = e164;
          _accepted = false;
          _go(_Step.code);
        },
      ),
      _Step.code => CodeStep(
        phoneE164: _phone,
        lastSentAt: now,
        sendCount: 1,
        now: DateTime.now,
        accepted: _accepted,
        onAcceptedShown: () {
          final shown = _shown;
          if (shown != null && !shown.isCompleted) shown.complete();
        },
        onCode: _codeDone,
        onResend: () {},
        onChangeNumber: _back,
      ),
      _Step.consent => ConsentStep(
        // A guest goes on to Opinions; a new account sees "You're in".
        onAgree:
            () =>
                _guest
                    ? context.go('/opinions')
                    : context.go(
                      YoureInScreen.location(
                        next: widget.path == AppPath.relationship
                            ? '/invite-partner'
                            : '/home',
                        path: widget.path,
                      ),
                      extra: _name,
                    ),
        onNotNow:
            () =>
                _guest
                    ? _go(_Step.phone, forward: false)
                    : context.go('/welcome'),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child:
          _step == _Step.consent
              ? KeyedSubtree(
                key: ValueKey(_step),
                child: _withProgress(_stepWidget()),
              )
              : SharedAxisStep(
                stepKey: _step,
                forward: _forward,
                choreographed: true,
                child: _withProgress(_stepWidget()),
              ),
    );
  }
}

class _StopsHere extends StatelessWidget {
  const _StopsHere({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('The preview stops here', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('This would open $location', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Back to the preview'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The system's notifications dialog, as iOS shows it, for the preview.
class _PreviewPushAsk implements SignUpPushAsk {
  @override
  Future<bool> canAskBeforeSignIn() async => true;

  @override
  Future<PushAskOutcome> askBeforeSignIn() async => PushAskOutcome.granted;

  static Future<void> dialog(BuildContext context) => showCupertinoDialog<void>(
    context: context,
    builder:
        (context) => CupertinoAlertDialog(
          title: const Text(
            '\u201cAttune\u201d Would Like to Send You Notifications',
          ),
          content: const Text(
            'Notifications may include alerts, sounds and icon badges. '
            'These can be configured in Settings.',
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text("Don't Allow"),
            ),
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('Allow'),
            ),
          ],
        ),
  );
}
