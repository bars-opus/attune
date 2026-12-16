import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/motion/step_motion.dart' show kStepContentOffset;
import 'package:attune/core/notifications/services/onesignal_service.dart'
    show signUpPushAskNeededProvider;
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/path_cards.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// WL1 · Welcome (`/welcome`, Spec 1 §3.1; owner 2026-11-26): "What brings
/// you to Attune?". Pushed by the intro's Get started; a tap on one of the
/// three paths starts sign-up for it (A1), and the account is made on that
/// path, never asked again (A6). Nothing is preselected and nothing here
/// touches the network. Back returns to the intro, or to [backTo].
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, this.backTo, this.path});

  /// Where A1's Back goes (passed on as sign-up's `back`), and Welcome's
  /// own when nothing is under it: the guest tab opens Welcome with its
  /// own (fix round I-2). Null: Welcome, and the intro.
  final String? backTo;

  /// The path chosen before, handed back by sign-up's Back (owner
  /// 2026-12-15): Welcome opens with it still chosen.
  final AppPath? path;

  /// Any button marks first launch done, exactly as IntroScreen does, so
  /// the router doesn't bounce the next route back here. Both providers are
  /// read before the write, so Welcome closing meanwhile (an invite link,
  /// the flag going off) still completes it (review M-1).
  static Future<void> leave(
    BuildContext context,
    WidgetRef ref,
    String location,
  ) async {
    final preferences = ref.read(preferencesServiceProvider);
    final routing = ref.read(routingNotifierProvider);
    await preferences.setFirstLaunchCompleted();
    routing.completeFirstLaunch();
    if (context.mounted) context.go(location);
  }

  /// `/signup?entry=…`, with `back` when the first step's back button
  /// should return somewhere other than Welcome, and `path` (its enum name)
  /// for the path chosen here.
  static String signUpLocation(String entry, {String? back, AppPath? path}) =>
      Uri(
        path: RouteNames.signUp,
        queryParameters: {
          'entry': entry,
          if (back != null) 'back': back,
          if (path != null) 'path': path.name,
        },
      ).toString();

  /// How long the cross-fade from the intro takes.
  static const transitionDuration = Duration(milliseconds: 450);

  /// The route's way in (owner 2026-11-27): no slide. The intro holds
  /// still while Welcome fades in over it and settles from a touch
  /// smaller; back plays it in reverse. With reduce motion it simply
  /// appears.
  static Widget transition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final incoming = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
      reverseCurve: const Interval(0.3, 1, curve: Curves.easeInCubic),
    );
    // Covered by sign-up: its words step aside the way a step's do, while
    // its back button and Continue fly on as heroes (owner 2026-11-28).
    final leaving = CurvedAnimation(
      parent: secondaryAnimation,
      curve: const Interval(0, 0.3, curve: Easing.emphasizedAccelerate),
    );
    final sign =
        Directionality.maybeOf(context) == TextDirection.rtl ? -1.0 : 1.0;
    return FadeTransition(
      opacity: incoming,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(incoming),
        // Covered, the words go but the background stays: `go` leaves
        // nothing under this page (review 2026-11-28).
        child: ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: FadeTransition(
            opacity: ReverseAnimation(leaving),
            child: AnimatedBuilder(
              animation: leaving,
              child: child,
              builder:
                  (context, child) => Transform.translate(
                    offset: Offset(
                      -sign * kStepContentOffset * leaving.value,
                      0,
                    ),
                    child: child,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  /// A card (or the invite link) was tapped: a second tap does nothing
  /// (fix round M-3), so one path is counted and opened.
  bool _leaving = false;

  /// The card picked so far (owner 2026-11-27): it opens up; nothing moves
  /// until Continue.
  AppPath? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.path;
  }

  /// A path card: counted (the keys keep their server names), then A1 for
  /// that path.
  void _choose(AppPath path) {
    if (_leaving) return;
    _leaving = true;
    ref.read(metricCounterProvider).bump(switch (path) {
      AppPath.relationship => ClientMetricKey.welcomePreviewRelationship,
      AppPath.dating => ClientMetricKey.welcomePreviewDating,
      AppPath.justMe => ClientMetricKey.welcomePreviewJustMe,
    });
    WelcomeScreen.leave(
      context,
      ref,
      WelcomeScreen.signUpLocation('new', back: widget.backTo, path: path),
    );
  }

  /// Back to what pushed Welcome (the intro, the guest tab); reached any
  /// other way (A1's back), [WelcomeScreen.backTo] or the intro opens in
  /// its place.
  void _back() {
    final router = GoRouter.of(context);
    router.canPop()
        ? router.pop()
        : router.go(widget.backTo ?? RouteNames.start);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final canPop = GoRouter.of(context).canPop();

    return PopScope(
      // System back as the back button: the intro under Welcome, or the
      // intro in its place.
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: FlowProgress(
        // The first of a new account's six screens (owner 2026-11-28).
        step: kFlowProgressWelcome,
        // Seven when sign-up will ask about notifications (owner
        // 2026-11-28).
        total: flowProgressTotal(
          asksNotifications:
              ref.watch(signUpPushAskNeededProvider).valueOrNull ?? false,
        ),
        child: FlowFrame(
        title: loc.flow_pathTitle,
        onBack: _back,
        backHeroTag: flowBackHeroTag,
        centered: true,
        typeTitle: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PathCards(
              selected: _selected,
              onPick: (path) => setState(() => _selected = path),
            ),
            // Right under the choice it is about: takes the weight off
            // picking the "right" card (owner 2026-11-28).
            Gap(Spacing.md.h),
            Text(
              loc.flow_welcomeChangeAnyTime,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        // Continue, then the 18+ line and Terms / Privacy in one row at the
        // bottom of the screen (owner 2026-11-27).
        actions: [
          FlowPrimaryButton(
            label: loc.flow_continue,
            // The intro's Get started flies in as this (owner 2026-11-27).
            heroTag: flowStartHeroTag,
            onPressed: _selected == null ? null : () => _choose(_selected!),
          ),
          Text(
            loc.flow_welcomeFooter,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Row(
            children: [
              // Ruling C6: the shared read-only legal sheets.
              Flexible(
                child: FlowTextLink(
                  label: loc.flow_linkTerms,
                  alignment: AlignmentDirectional.centerStart,
                  onPressed: () => showTermsSheet(context),
                ),
              ),
              Flexible(
                child: FlowTextLink(
                  label: loc.flow_linkPrivacy,
                  alignment: AlignmentDirectional.centerEnd,
                  onPressed: () => showPrivacySheet(context),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
