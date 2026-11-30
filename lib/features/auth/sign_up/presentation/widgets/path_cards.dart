import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/documentations/user_manual/widgets/drawer_section.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/flags/public_app_config.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/auth/sign_up/data/path_docs.dart';
import 'package:attune/features/auth/sign_up/domain/country_names.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

/// The three ways to use Attune as cards: the one chooser for Welcome, A6
/// and Settings -> How you use Attune (owner 2026-11-30). A tap only picks;
/// the screen's own Continue acts.
class PathCards extends ConsumerStatefulWidget {
  const PathCards({
    super.key,
    required this.selected,
    required this.onPick,
    this.notes = const {},
  });

  final AppPath? selected;

  /// A card that isn't the picked one.
  final ValueChanged<AppPath> onPick;

  /// A line always shown on a path's card.
  final Map<AppPath, String> notes;

  @override
  ConsumerState<PathCards> createState() => _PathCardsState();
}

class _PathCardsState extends ConsumerState<PathCards>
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

  void _pick(AppPath path) {
    if (widget.selected == path) return;
    ref.read(hapticsProvider).selection();
    widget.onPick(path);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // Read ahead, so Read more names what is switched on.
    ref.watch(documentationFlagsProvider);
    return Semantics(
      container: true,
      label: loc.flow_pathGroupSemantics,
      explicitChildNodes: true,
      child: Column(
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
                child: PathCard(
                  icon: pathIcon(path),
                  title: pathTitle(loc, path),
                  line: pathLine(loc, path),
                  note: widget.notes[path],
                  selected: widget.selected == path,
                  onTap: () => _pick(path),
                  onReadMore: () => showPathGuide(context, ref, path),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

IconData pathIcon(AppPath path) => switch (path) {
  AppPath.relationship => Icons.favorite_outline,
  AppPath.dating => Icons.waving_hand_outlined,
  AppPath.justMe => Icons.person_outline,
};

String pathTitle(AppLocalizations loc, AppPath path) => switch (path) {
  AppPath.relationship => loc.flow_pathRelationshipTitle,
  AppPath.dating => loc.flow_pathDatingTitle,
  AppPath.justMe => loc.flow_pathJustMeTitle,
};

String pathLine(AppLocalizations loc, AppPath path) => switch (path) {
  AppPath.relationship => loc.flow_pathRelationshipLine,
  AppPath.dating => loc.flow_pathDatingLine,
  AppPath.justMe => loc.flow_pathJustMeLine,
};

/// "Read more": the path as a short manual topic, with its
/// Documentation and FAQs tabs (owner 2026-11-27).
void showPathGuide(BuildContext context, WidgetRef ref, AppPath path) {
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

/// One of the three cards (owner 2026-11-27): an [InfoRowWidget] in a
/// lightly raised CardInkWell, pill-round, its icon at the start and a radio
/// at the end. Picked, the card turns the light green, its radio and icon
/// circle the app's green, and it opens up, with a plain ease-in, to show
/// its line and "Read more".
class PathCard extends StatelessWidget {
  const PathCard({
    required this.icon,
    required this.title,
    required this.line,
    required this.selected,
    required this.onTap,
    required this.onReadMore,
    this.note,
  });

  final IconData icon;
  final String title;
  final String line;

  /// Always shown under the title ("Not open in Nigeria yet").
  final String? note;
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
        inMutuallyExclusiveGroup: true,
        checked: selected,
        label: [
          loc.flow_welcomeCardSemantics(title, line),
          if (note != null) note!,
        ].join(' '),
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
            bottomWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note != null)
                  ExcludeSemantics(
                    child: Text(
                      note!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color:
                            selected
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onSurface,
                      ),
                    ),
                  ),
                DrawerSection(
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
