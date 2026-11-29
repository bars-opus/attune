import 'dart:math' as math;

import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/documentations/user_manual/data/chat_docs.dart';
import 'package:attune/app/documentations/user_manual/data/dating_mode_docs.dart';
import 'package:attune/app/documentations/user_manual/data/games_docs.dart';
import 'package:attune/app/documentations/user_manual/data/healing_docs.dart';
import 'package:attune/app/documentations/user_manual/data/love_language_quiz_docs.dart';
import 'package:attune/app/documentations/user_manual/data/reflection_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/safety_docs.dart';
import 'package:attune/app/documentations/user_manual/data/together_docs.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/app/theme/app_theme.dart' show ColorSchemeExtension;
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_arriving_cards.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/onboarding/domain/home_state.dart' show AppPath;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// "You're in" (owner 2026-11-28): once, right after a new account agrees
/// to the terms. A soft green bloom behind the typed title, the three tools
/// waiting on the path chosen on Welcome dropping in one by one, and one
/// button on to where the person was going anyway ([next]: the invite for a
/// partner, home otherwise). Returning people and guests never see it.
class YoureInScreen extends StatelessWidget {
  const YoureInScreen({super.key, required this.next, this.path, this.name});

  /// Where "Let's begin" goes.
  final String next;
  final AppPath? path;
  final String? name;

  /// This screen's location, carrying where it leads.
  /// The name never goes in it (a location is logged and can be linked
  /// to): it travels as the route's `extra` (checklist 1.11).
  static String location({required String next, AppPath? path}) => Uri(
    path: RouteNames.youreIn,
    queryParameters: {
      'next': safeNext(next),
      if (path != null) 'path': path.wire,
    },
  ).toString();

  /// Where "Let's begin" may lead: only where a finished sign-up goes;
  /// anything else (a crafted link) is home (checklist 2.1).
  static String safeNext(String? next) => switch (next) {
    RouteNames.invitePartner ||
    RouteNames.joinInvite ||
    RouteNames.onboarding => next!,
    _ => RouteNames.home,
  };

  /// The name as the route's `extra` gives it: a string the sign-up's own
  /// rule allows (40 characters or fewer), else none.
  static String? safeName(Object? extra) {
    if (extra is! String) return null;
    final name = extra.trim();
    return name.isEmpty || name.characters.length > 40 ? null : name;
  }

  List<FlowCardItem> _tools(AppLocalizations loc) => switch (path) {
    AppPath.relationship => [
      (
        icon: Icons.chat_bubble_outline_rounded,
        title: loc.youreIn_partnerChat,
        line: loc.youreIn_partnerChatLine,
      ),
      (
        icon: Icons.event_outlined,
        title: loc.youreIn_partnerTogether,
        line: loc.youreIn_partnerTogetherLine,
      ),
      (
        icon: Icons.favorite_border_rounded,
        title: loc.youreIn_partnerCheckIns,
        line: loc.youreIn_partnerCheckInsLine,
      ),
    ],
    AppPath.dating => [
      (
        icon: Icons.waving_hand_outlined,
        title: loc.youreIn_datingIntros,
        line: loc.youreIn_datingIntrosLine,
      ),
      (
        icon: Icons.favorite_border_rounded,
        title: loc.youreIn_datingMutual,
        line: loc.youreIn_datingMutualLine,
      ),
      (
        icon: Icons.shield_outlined,
        title: loc.youreIn_datingSafety,
        line: loc.youreIn_datingSafetyLine,
      ),
    ],
    AppPath.justMe || null => [
      (
        icon: Icons.edit_note_rounded,
        title: loc.youreIn_meJournal,
        line: loc.youreIn_meJournalLine,
      ),
      (
        icon: Icons.quiz_outlined,
        title: loc.youreIn_meQuizzes,
        line: loc.youreIn_meQuizzesLine,
      ),
      (
        icon: Icons.spa_outlined,
        title: loc.youreIn_meHealing,
        line: loc.youreIn_meHealingLine,
      ),
    ],
  };

  /// Each tool's guide, in the tools' order (owner 2026-11-28: a tap opens
  /// it, with its FAQs).
  List<DocumentationModule> get _guides => switch (path) {
    AppPath.relationship => [ChatDocs(), TogetherDocs(), GamesDocs()],
    AppPath.dating => [DatingModeDocs(), DatingModeDocs(), SafetyDocs()],
    AppPath.justMe ||
    null => [ReflectionJournalDocs(), LoveLanguageQuizDocs(), HealingDocs()],
  };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final named = name?.trim();
    final title =
        named == null || named.isEmpty
            ? loc.youreIn_title
            : loc.youreIn_titleNamed(named);
    final hint = switch (path) {
      AppPath.relationship => loc.youreIn_hintRelationship,
      AppPath.dating => loc.youreIn_hintDating,
      AppPath.justMe || null => loc.youreIn_hintJustMe,
    };
    final invite = next == RouteNames.invitePartner;
    return PopScope(
      // The account exists: no way back into sign-up from here.
      canPop: false,
      child: Stack(
        children: [
          FlowFrame(
            title: title,
            titleLead: named == null || named.isEmpty ? null : named,
            typeTitle: true,
            // The title centred, the summary from the start (owner
            // 2026-11-28).
            textCentered: true,
            hintCentered: false,
            hint: hint,
            body: _ToolTiles(tools: _tools(loc), guides: _guides),
            actions: [
              FlowPrimaryButton(
                label: invite ? loc.youreIn_invite : loc.youreIn_begin,
                onPressed: () => context.go(next),
              ),
              // Straight home for now (owner 2026-11-28). Only when the
              // button leads somewhere else first: else it is the button.
              if (next != RouteNames.home)
                FlowTextLink(
                  label: loc.youreIn_skip,
                  onPressed: () => context.go(RouteNames.home),
                ),
            ],
          ),
          // Over everything, taking no taps, gone once it has bloomed.
          const Positioned.fill(
            child: IgnorePointer(child: ExcludeSemantics(child: _Bloom())),
          ),
        ],
      ),
    );
  }
}

/// A soft burst of green petals from behind the title, once: they drift
/// out, turn a little and fade (owner 2026-11-28: calmer than confetti).
/// Nothing with reduce motion.
class _Bloom extends StatefulWidget {
  const _Bloom();

  @override
  State<_Bloom> createState() => _BloomState();
}

class _BloomState extends State<_Bloom> with SingleTickerProviderStateMixin {
  late final AnimationController _bloom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final List<_Petal> _petals;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // Fixed seed: the same bloom every time (and in tests).
    final random = math.Random(7);
    _petals = List.generate(26, (i) {
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.6;
      return _Petal(
        angle: angle,
        distance: 90 + random.nextDouble() * 170,
        size: 7 + random.nextDouble() * 9,
        spin: (random.nextDouble() - 0.5) * 4,
        shade: random.nextInt(3),
        delay: random.nextDouble() * 0.25,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!reduceMotionOf(context)) _bloom.forward();
  }

  @override
  void dispose() {
    _bloom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shades = [
      scheme.primary,
      Color.lerp(scheme.primary, Colors.white, 0.35)!,
      Color.lerp(scheme.primary, Colors.white, 0.6)!,
    ];
    return AnimatedBuilder(
      animation: _bloom,
      builder:
          (context, _) =>
              _bloom.value == 0 || _bloom.isCompleted
                  ? const SizedBox.shrink()
                  : CustomPaint(
                    painter: _BloomPainter(
                      t: _bloom.value,
                      petals: _petals,
                      shades: shades,
                    ),
                  ),
    );
  }
}

class _Petal {
  const _Petal({
    required this.angle,
    required this.distance,
    required this.size,
    required this.spin,
    required this.shade,
    required this.delay,
  });

  final double angle;
  final double distance;
  final double size;
  final double spin;
  final int shade;
  final double delay;
}

class _BloomPainter extends CustomPainter {
  _BloomPainter({required this.t, required this.petals, required this.shades});

  final double t;
  final List<_Petal> petals;
  final List<Color> shades;

  @override
  void paint(Canvas canvas, Size size) {
    // Behind the title, near the top of the screen.
    final origin = Offset(size.width / 2, size.height * 0.22);
    for (final petal in petals) {
      final local = ((t - petal.delay) / (1 - petal.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final travel = Curves.easeOutCubic.transform(local);
      // A little fall after the burst.
      final fall = 40 * local * local;
      final at =
          origin +
          Offset(math.cos(petal.angle), math.sin(petal.angle)) *
              (petal.distance * travel) +
          Offset(0, fall);
      final fade = local < 0.6 ? 1.0 : 1 - (local - 0.6) / 0.4;
      final paint =
          Paint()..color = shades[petal.shade].withValues(alpha: 0.85 * fade);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(petal.angle + petal.spin * local)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: petal.size,
            height: petal.size * 0.55,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_BloomPainter old) => old.t != t;
}

/// The path's three tools as a small bento (owner 2026-11-28: not a list,
/// not the notifications' drop-in): the first large across the top, the
/// other two side by side under it. Each has a soft green wash and a big
/// icon, and they rise and grow into place one after another, a moment
/// after the bloom. At very large text the two small ones stack; with
/// reduce motion or a screen reader they are simply there.
class _ToolTiles extends StatefulWidget {
  const _ToolTiles({required this.tools, required this.guides});

  final List<FlowCardItem> tools;
  final List<DocumentationModule> guides;

  @override
  State<_ToolTiles> createState() => _ToolTilesState();
}

class _ToolTilesState extends State<_ToolTiles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _started = false;

  /// Each tile's share of the whole: after the title starts, one by one.
  /// As Welcome's path cards come in (owner 2026-11-29): 120 ms apart,
  /// each 420 ms, of 900 ms.
  static (double, double) _window(int i) => (
    (250 + i * 120) / 900,
    ((250 + i * 120 + 420) / 900).clamp(0.0, 1.0),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context) || MediaQuery.accessibleNavigationOf(context)) {
      _arrive.value = 1;
    } else {
      _arrive.forward();
    }
  }

  @override
  void dispose() {
    _arrive.dispose();
    super.dispose();
  }

  /// The app's green, then its blue, then its amber (owner 2026-11-29).
  static Color _tint(BuildContext context, int i) {
    final scheme = Theme.of(context).colorScheme;
    return switch (i % 3) {
      0 => scheme.primary,
      1 => scheme.info,
      _ => scheme.warning,
    };
  }

  Widget _arriving(int i, Widget tile) {
    final (start, end) = _window(i);
    return AnimatedBuilder(
      animation: _arrive,
      child: tile,
      builder: (context, child) {
        final p = ((_arrive.value - start) / (end - start)).clamp(0.0, 1.0);
        // Fades and slides up, as Welcome's cards.
        final t = Curves.easeOutCubic.transform(p);
        return Opacity(
          opacity: t,
          alwaysIncludeSemantics: true,
          child: FractionalTranslation(
            translation: Offset(0, 0.25 * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tools = widget.tools;
    if (tools.length < 3) {
      return Column(
        children: [
          for (final (i, t) in tools.indexed)
            _arriving(
              i,
              _Tile(
                tool: t,
                guide: widget.guides[i],
                tint: _tint(context, i),
                large: true,
              ),
            ),
        ],
      );
    }
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    final small = [
      _arriving(
        1,
        _Tile(tool: tools[1], guide: widget.guides[1], tint: _tint(context, 1)),
      ),
      _arriving(
        2,
        _Tile(tool: tools[2], guide: widget.guides[2], tint: _tint(context, 2)),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _arriving(
          0,
          _Tile(
            tool: tools[0],
            guide: widget.guides[0],
            tint: _tint(context, 0),
            large: true,
          ),
        ),
        const SizedBox(height: 12),
        if (stacked) ...[
          small[0],
          const SizedBox(height: 12),
          small[1],
        ] else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: small[0]),
                const SizedBox(width: 12),
                Expanded(child: small[1]),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tool,
    required this.guide,
    required this.tint,
    this.large = false,
  });

  /// This tile's own colour for its icon and the circle behind it.
  final Color tint;

  final FlowCardItem tool;

  /// Opened on a tap: the tool's guide and its FAQs.
  final DocumentationModule guide;

  void _open(BuildContext context) =>
      BottomSheetUtils.showDocumentationBottomSheet(
        context: context,
        widget: DocumentationTabView(
          module: guide,
          showDocumentationFirst: true,
        ),
      );
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Each tile its own colour, the circle a light tint of it (owner
    // 2026-11-29).
    final icon = DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: EdgeInsets.all(large ? 14 : 11),
        child: Icon(tool.icon, size: large ? 30 : 24, color: tint),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          tool.title,
          style: (large
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyLarge)
              ?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          tool.line,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final loc = AppLocalizations.of(context)!;
    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: loc.youreIn_openGuide,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(kFlowCardRadius),
            // Plain surface: white in light mode, the raised dark in dark
            // mode, a step lighter than the neutral page (owner
            // 2026-11-29).
            color: scheme.surface,
            // A soft lift under each tile (owner 2026-11-28).
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: theme.shadowColor.withValues(alpha: 0.04),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(kFlowCardRadius),
              onTap: () => _open(context),
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.all(large ? 20 : 16),
                    child:
                        large
                            ? Row(
                              children: [
                                icon,
                                const SizedBox(width: 16),
                                Expanded(child: words),
                              ],
                            )
                            : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                icon,
                                const SizedBox(height: 14),
                                words,
                              ],
                            ),
                  ),
                  // A quiet sign that it opens more.
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.arrow_outward_rounded,
                        size: 18,
                        color: scheme.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
