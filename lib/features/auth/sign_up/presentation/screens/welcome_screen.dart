import 'package:attune/features/auth/sign_up/data/path_docs.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/documentations/user_manual/widgets/drawer_section.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/core/flags/public_app_config.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/auth/sign_up/domain/country_names.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/step_motion.dart' show kStepContentOffset;
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart'
    show signUpPushAskNeededProvider;
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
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
  const WelcomeScreen({super.key, this.backTo});

  /// Where A1's Back goes (passed on as sign-up's `back`), and Welcome's
  /// own when nothing is under it: the guest tab opens Welcome with its
  /// own (fix round I-2). Null: Welcome, and the intro.
  final String? backTo;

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

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  /// The cards rise in one after another as the question types (owner
  /// 2026-11-27); with reduce motion they are simply there.
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entered) return;
    _entered = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  /// Card [i]'s share of the entrance: starts as the question is half
  /// typed, 120 ms apart, each 420 ms.
  Animation<double> _cardIn(int i) {
    final start = (250 + i * 120) / 900;
    final end = (250 + i * 120 + 420) / 900;
    return CurvedAnimation(
      parent: _enter,
      curve: Interval(start, end.clamp(0, 1), curve: Curves.easeOutCubic),
    );
  }
  /// A card (or the invite link) was tapped: a second tap does nothing
  /// (fix round M-3), so one path is counted and opened.
  bool _leaving = false;

  /// The card picked so far (owner 2026-11-27): it opens up; nothing moves
  /// until Continue.
  AppPath? _selected;

  /// A card picked (owner 2026-11-28): a selection tick, only when the
  /// pick changes.
  void _pick(AppPath path) {
    if (_selected == path) return;
    ref.read(hapticsProvider).selection();
    setState(() => _selected = path);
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
    // Read ahead, so Read more names what is switched on.
    ref.watch(documentationFlagsProvider);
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
            for (final (i, path) in AppPath.values.indexed) ...[
              // Between the sm and smMd steps (owner 2026-11-27).
              if (i > 0) Gap(10.h),
              FadeTransition(
                opacity: _cardIn(i),
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(_cardIn(i)),
                  child: _PathCard(
                    icon: _icon(path),
                    title: _title(loc, path),
                    line: _line(loc, path),
                    selected: _selected == path,
                    onTap: () => _pick(path),
                    onReadMore: () => _readMore(path),
                  ),
                ),
              ),
            ],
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

  IconData _icon(AppPath path) => switch (path) {
    AppPath.relationship => Icons.favorite_outline,
    AppPath.dating => Icons.waving_hand_outlined,
    AppPath.justMe => Icons.person_outline,
  };

  String _title(AppLocalizations loc, AppPath path) => switch (path) {
    AppPath.relationship => loc.flow_pathRelationshipTitle,
    AppPath.dating => loc.flow_pathDatingTitle,
    AppPath.justMe => loc.flow_pathJustMeTitle,
  };

  String _line(AppLocalizations loc, AppPath path) => switch (path) {
    AppPath.relationship => loc.flow_pathRelationshipLine,
    AppPath.dating => loc.flow_pathDatingLine,
    AppPath.justMe => loc.flow_pathJustMeLine,
  };

  /// "Read more": the path as a short manual topic, with its
  /// Documentation and FAQs tabs (owner 2026-11-27).
  void _readMore(AppPath path) {
    final loc = AppLocalizations.of(context)!;
    final open = ref.read(datingOpenCountriesProvider);
    // Gated features are named only while their flag is on; unread is off.
    final enabled =
        ref.read(documentationFlagsProvider).valueOrNull ?? const <String>{};
    final DocumentationModule module = switch (path) {
      AppPath.relationship => WithYourPartnerDocs(enabled: enabled),
      AppPath.dating => MeetingSomeoneDocs(
        countries:
            open.isEmpty
                ? null
                : loc.flow_previewDatingCountries(
                  formatCountryList(
                    open,
                    nameOf:
                        (iso) => countryNameFor(
                          iso,
                          special: const {'GB': 'the UK', 'US': 'the US'},
                        ),
                    pair: (a, b) => '$a and $b',
                  ),
                ),
      ),
      AppPath.justMe => JustForYouDocs(enabled: enabled),
    };
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      showButtons: false,
      widget: DocumentationTabView(module: module),
    );
  }
}

/// One of the three cards (owner 2026-11-27): an [InfoRowWidget] in a
/// lightly raised CardInkWell, pill-round, its icon at the start and a radio
/// at the end. Picked, the card turns the light green, its radio and icon
/// circle the app's green, and it opens up, with a plain ease-in, to show
/// its line and "Read more".
class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.icon,
    required this.title,
    required this.line,
    required this.selected,
    required this.onTap,
    required this.onReadMore,
  });

  final IconData icon;
  final String title;
  final String line;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onReadMore;

  static const _radius = BorderRadiusTokens.xlAll;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : AnimationDurations.fast;
    // Card is the one semantics node: the label below joins it with the
    // tap; Read more stays its own button.
    return CardInkWell(
      onTap: onTap,
      margin: EdgeInsets.zero,
      // Just lifted off the background; more reads as a button.
      elevation: 0.5,
      borderRadius: _radius,
      borderColor: Colors.transparent,
      // The light green when picked (owner 2026-11-27, brought back).
      color: selected ? colorScheme.primaryContainer : colorScheme.surface,
      padding: EdgeInsets.symmetric(
        horizontal: Spacing.md.w,
        // Between the md and lg steps (owner 2026-11-27).
        vertical: 20.h,
      ),
      child: Semantics(
        button: true,
        selected: selected,
        label: loc.flow_welcomeCardSemantics(title, line),
        child: InfoRowWidget(
            title: title,
            subtitle: '',
            // The icon alone; the picked card's sits light in a solid
            // green circle, rising into it (owner 2026-11-27/28).
            leadingWidget: _PathIcon(icon: icon, selected: selected),
            // The row's leading box is the circle's own size (its default
            // 45 made the cards taller, owner 2026-11-28).
            avatarRadius: _PathIcon.diameter,
            showAvatar: false,
            showDivider: false,
            pinAvatar: false,
            titleBuilder: (t) => ExcludeSemantics(child: t),
            titleStyle: theme.textTheme.titleMedium?.copyWith(
              color:
                  selected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            trailing: ExcludeSemantics(
              child: _Radio(selected: selected, duration: duration),
            ),
            // Opens as the manual's sections and FAQs do (owner
            // 2026-11-28): the line unrolls under the title and drops
            // into place; closing lifts it away, then folds.
            bottomWidget: DrawerSection(
              open: selected,
              header: (_) => const SizedBox.shrink(),
              rows: [
                Padding(
                  padding: EdgeInsets.only(top: Spacing.xs.h),
                  child: _LineWithReadMore(
                    line: line,
                    onReadMore: onReadMore,
                  ),
                ),
              ],
            ),
        ),
      ),
    );
  }
}

/// A small, thin radio (owner 2026-11-27): the ring 1.5 wide, the dot in
/// the app's green when picked.
class _Radio extends StatelessWidget {
  const _Radio({required this.selected, required this.duration});

  final bool selected;
  final Duration duration;

  static const double _size = 18;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ring = selected ? colorScheme.primary : colorScheme.outline;
    return AnimatedContainer(
      duration: duration,
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 1.5),
      ),
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        width: selected ? _size / 2 : 0,
        height: selected ? _size / 2 : 0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

/// The card's line with "Read more" at its end, in the app's green, on the
/// same line (owner 2026-11-27). The line is already in the card's label,
/// so a screen reader hears only the "Read more" button here.
class _LineWithReadMore extends StatefulWidget {
  const _LineWithReadMore({required this.line, required this.onReadMore});

  final String line;
  final VoidCallback onReadMore;

  @override
  State<_LineWithReadMore> createState() => _LineWithReadMoreState();
}

class _LineWithReadMoreState extends State<_LineWithReadMore> {
  late final TapGestureRecognizer _tap =
      TapGestureRecognizer()..onTap = () => widget.onReadMore();

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: loc.flow_readMore,
      onTap: widget.onReadMore,
      excludeSemantics: true,
      child: Text.rich(
          TextSpan(
            text: '${widget.line} ',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
            ),
            children: [
              TextSpan(
                text: loc.flow_readMore,
                recognizer: _tap,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: colorScheme.primary,
                ),
              ),
            ],
          ),
      ),
    );
  }
}

/// A card's icon: plain green; picked, it sits light on a solid green
/// circle, rising into it from below as the circle reveals it (owner
/// 2026-11-28). No pop and no growing: the card's own opening is the main
/// movement. Its box is the same size either way, so the row never shifts.
class _PathIcon extends StatefulWidget {
  const _PathIcon({required this.icon, required this.selected});

  final IconData icon;
  final bool selected;

  /// The circle, and the box the icon sits in either way.
  static double get diameter => 32.h;

  @override
  State<_PathIcon> createState() => _PathIconState();
}

class _PathIconState extends State<_PathIcon>
    with SingleTickerProviderStateMixin {
  // Made up front: a late one first touched in dispose() would be created
  // while its element is already leaving the tree.
  late final AnimationController _slide;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: AnimationDurations.medium,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(_PathIcon old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected &&
        !MediaQuery.disableAnimationsOf(context)) {
      _slide.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final diameter = _PathIcon.diameter;
    final icon = Icon(
      widget.icon,
      size: 21.h,
      color: widget.selected ? colorScheme.onPrimary : colorScheme.primary,
    );
    if (!widget.selected) {
      return SizedBox.square(
        dimension: diameter,
        child: Center(child: icon),
      );
    }
    // The circle is there at once; the icon rises into it from below,
    // clipped by the circle, as if the circle reveals it.
    final eased = CurvedAnimation(parent: _slide, curve: Curves.easeOutCubic);
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.primary,
      ),
      child: ClipOval(
        child: AnimatedBuilder(
          animation: eased,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, diameter * 0.75 * (1 - eased.value)),
            child: child,
          ),
          child: Center(child: icon),
        ),
      ),
    );
  }
}
