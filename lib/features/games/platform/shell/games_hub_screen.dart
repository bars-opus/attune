import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/games/platform/game_account.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_session_status.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/legacy/legacy_game_opener.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_backdrop.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:attune/features/games/platform/shell/game_hub_category_rows.dart';
import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/shell/game_hub_carousel.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_tap_guard.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/pull_to_grow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

/// Every game, and every game in progress. Route: /games/hub.
///
/// The games in progress first (Continue), each saying whose move it is;
/// then the launch games as a swipeable row of artwork cards; then the games
/// still to come, small and dimmed.
class GamesHubScreen extends ConsumerStatefulWidget {
  const GamesHubScreen({super.key, this.inSheet = false});

  /// Shown in a sheet ([showGamesHubSheet]): the round button closes it.
  final bool inSheet;

  @override
  ConsumerState<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends ConsumerState<GamesHubScreen>
    with GameRouteResume<GamesHubScreen>, GameTapGuard<GamesHubScreen> {
  /// The page's scroll: pulled down at the top, the controller grows.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The hub is in front again after a game or a landing page: a game may
  /// have started or ended there without an event the list heard. A
  /// relationship read that failed is tried again with it, or the list
  /// would fail the same way. The partner's name is read again (a rename
  /// shows now, not after a restart).
  @override
  void onRouteResumed() {
    retryFailedRelationshipRead(ref);
    rereadGamePartnerName(ref);
    ref.invalidate(activeGamesProvider);
  }

  void _openLanding(GameDefinition definition) {
    runOnce(definition.gameType, () {
      // Not awaited: the push lasts until the landing page is closed.
      unawaited(
        context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': definition.gameType},
        ),
      );
    });
  }

  void _openSession(String gameType, String sessionId) {
    runOnce(gameType, () {
      final controller =
          ref.read(gameRegistryProvider).byType(gameType)?.controller;
      if (controller != null) {
        return controller.openSession(context, ref, sessionId: sessionId);
      }
      if (chatGameDestinationForType(gameType) == null) {
        // Nowhere to open it: its landing page says the game is not
        // available, rather than the row doing nothing.
        unawaited(
          context.pushNamed(
            'gameLanding',
            pathParameters: {'gameType': gameType},
          ),
        );
        return null;
      }
      return ref.read(legacyGameOpenerProvider)(
        context,
        gameType,
        sessionId: sessionId,
      );
    });
  }

  /// The launch games by category, in the catalogue's order.
  List<MapEntry<String, List<GameDefinition>>> _categories(
    List<GameDefinition> games,
  ) {
    final byName = <String, List<GameDefinition>>{};
    for (final definition in games) {
      (byName[definition.collectionLabel] ??= []).add(definition);
    }
    return byName.entries.toList();
  }

  Widget _sessionRow(Map<String, dynamic> row) {
    final registry = ref.read(gameRegistryProvider);
    return _SessionRow(
      key: ValueKey('games-hub-session-${row['id']}'),
      sessionId: row['id'] as String,
      gameType: row['game_type'] as String? ?? '',
      initiatorId: row['initiator_id'] as String?,
      definition: registry.byType(row['game_type'] as String?),
      onTap:
          () => _openSession(
            row['game_type'] as String? ?? '',
            row['id'] as String,
          ),
    );
  }

  /// The big artwork cards, swiped sideways; a list of them at large text.
  Widget _carousel(
    List<GameDefinition> games,
    bool Function(GameDefinition) plusFor,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final titles = [
          for (final d in games) d.titleIn(AppLocalizations.of(context)!),
        ];
        if (GameHubCarousel.fits(context, constraints.maxWidth, titles)) {
          return GameHubCarousel(
            games: games,
            plusFor: plusFor,
            onOpen: _openLanding,
            inset: _side,
          );
        }
        // Large text, or a name too long for a card: the same cards, full
        // width, one under another, as tall as their words need.
        return _inset(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final definition in games)
                Padding(
                  padding: const EdgeInsets.only(bottom: _gap),
                  child: GameHubCard(
                    key: ValueKey('game-hub-card-${definition.gameType}'),
                    definition: definition,
                    plus: plusFor(definition),
                    onTap: () => _openLanding(definition),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // A partner inviting, moving or finishing fetches the list again.
    ref.listen<AsyncValue<void>>(gameSessionEventsProvider, (_, next) {
      if (next.hasValue) ref.invalidate(activeGamesProvider);
    });

    final registry = ref.watch(gameRegistryProvider);
    // Subscriptions phase 3: 36 Questions starts need Couples (the tone
    // games mark their Spicy and Intimate rows instead).
    final access = ref.watch(premiumAccessProvider);
    bool plusFor(GameDefinition d) =>
        d.gameType == '36_questions' &&
        access.shouldMark(PremiumNeed.couples);
    final name = gamePartnerNameIn(ref.watch(gamePartnerNameProvider))?.trim();
    // Kept through a refetch; a list that failed to load shows no section.
    final sessions = [
      for (final row
          in ref.watch(activeGamesProvider).valueOrNull ??
              const <Map<String, dynamic>>[])
        if (row['id'] is String) row,
    ];
    final launch = registry.launch.toList();
    final comingSoon = registry.comingSoon.toList();
    // The games the two of you have played, most recent first.
    final played = <GameDefinition, DateTime>{
      for (final definition in launch)
        if (ref.watch(gamePlayStatsProvider(definition.gameType)).valueOrNull
            case final stats? when stats.played > 0)
          definition: stats.lastPlayed ?? DateTime(0),
    };
    final previous =
        played.keys.toList()
          ..sort((a, b) => played[b]!.compareTo(played[a]!));

    return Scaffold(
      backgroundColor: GameTheme.ground,
      body: GameBackdrop(
        // No game's colour: the hub is the ground the games sit on.
        theme: const GameTheme(primary: GameTheme.ground),
        child: SafeArea(
          bottom: false,
          child: GameContentWidth(
            maxWidth: ContentWidth.list,
            child: ListView(
              controller: _scroll,
              // Elastic at the top on every phone: the pull grows the
              // controller by the title, as the days-together hearts.
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              // No side padding on the list itself: the carousel runs to the
              // edges so the cards beside the centre peek in. Everything else
              // is inset by _side.
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 40),
              children: [
                _inset(
                  Row(
                    children: [
                      GameRoundButton(
                        icon:
                            widget.inSheet
                                ? Icons.close_rounded
                                : circleBackIcon(context),
                        semanticLabel:
                            widget.inSheet
                                ? GameText.close(AppLocalizations.of(context)!)
                                : GameText.back(AppLocalizations.of(context)!),
                        onTap:
                            widget.inSheet
                                ? () => Navigator.of(context).maybePop()
                                : () => leaveGameScreen(context),
                      ),
                      // In the sheet the controller rides in this row.
                      // Hidden for now (owner 2026-12-10, trying it out).
                      if (widget.inSheet && _sheetMark) ...[
                        const Spacer(),
                        // A big controller, tipped over: decoration only.
                        ExcludeSemantics(
                          // Past the sheet's right edge a little, cut off
                          // there.
                          child: Transform.translate(
                            offset: const Offset(8, 12),
                            // Its box is shorter than the icon: the glyph's
                            // own empty margin spills over, so the row sits
                            // close under the back button.
                            child: SizedBox(
                              width: 100,
                              height: 70,
                              child: OverflowBox(
                                maxHeight: 100,
                                child: PullToGrow(
                                  scroll: _scroll,
                                  // 2% at rest, stronger as the pull grows it.
                                  child: _PullFade(
                                    scroll: _scroll,
                                    child: const RotationTransition(
                                      turns: AlwaysStoppedAnimation(-0.05),
                                      child: Icon(
                                        Icons.sports_esports_rounded,
                                        key: ValueKey('games-hub-title-mark'),
                                        size: 100,
                                        color: GameTheme.mutedOnGround,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!widget.inSheet) ...[
                const SizedBox(height: 12),
                _inset(
                  Row(
                    children: [
                      // The title and who you play with, as one column.
                      // Left out in the sheet (owner 2026-12-10, a trial).
                      Expanded(
                        child: widget.inSheet
                            ? const SizedBox.shrink()
                            : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                GameText.games(AppLocalizations.of(context)!),
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  height: 1.05,
                                ),
                              ),
                            ),
                            // An empty line while the name is unknown, so
                            // the games don't move down when it arrives.
                            const SizedBox(height: 4),
                            Text(
                              name != null && name.isNotEmpty
                                  ? GameText.playWith(AppLocalizations.of(context)!, name)
                                  : '',
                              style: const TextStyle(
                                color: GameTheme.mutedOnGround,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // A big controller, tipped over: decoration only.
                      ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          // Its box is shorter than the icon: the glyph's
                          // own empty margin spills over, so the row sits
                          // close under the back button.
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: OverflowBox(
                              maxHeight: 100,
                              child: PullToGrow(
                                scroll: _scroll,
                                child: const RotationTransition(
                                  turns: AlwaysStoppedAnimation(-0.05),
                                  child: Icon(
                                    Icons.sports_esports_rounded,
                                    key: ValueKey('games-hub-title-mark'),
                                    size: 100,
                                    color: GameTheme.mutedOnGround,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ],
                if (sessions.isNotEmpty) ...[
                  _inset(_SectionTitle(GameText.continuePlaying(AppLocalizations.of(context)!))),
                  GameHubTwoRows(
                    side: _side,
                    children: [
                      for (final row in sessions) _sessionRow(row),
                    ],
                  ),
                ],
                if (previous.isNotEmpty) ...[
                  _inset(_SectionTitle(GameText.previouslyPlayed(AppLocalizations.of(context)!))),
                  _carousel(previous, plusFor),
                ],
                if (launch.isNotEmpty) ...[
                  // Each category is its own heading.
                  for (final category in _categories(launch))
                    GameHubCategoryRows(
                      key: ValueKey('game-hub-category-${category.key}'),
                      title: GameText.collectionName(
                        AppLocalizations.of(context)!,
                        category.key,
                      ),
                      games: category.value,
                      plusFor: plusFor,
                      onOpen: _openLanding,
                      side: _side,
                    ),
                ],
                if (comingSoon.isNotEmpty)
                  GameHubCategoryRows(
                    key: const ValueKey('game-hub-category-coming-soon'),
                    title: GameText.comingSoon(AppLocalizations.of(context)!),
                    games: comingSoon,
                    side: _side,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The hub in a tall sheet over the chat, instead of a page (owner
/// 2026-12-10, a trial).
Future<void> showGamesHubSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: GameTheme.ground,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder:
        (context) => const FractionallySizedBox(
          heightFactor: 0.95,
          child: GamesHubScreen(inSheet: true),
        ),
  );
}

/// Faint at rest; pulled down at the top, it comes up with the pull, from
/// [rest] to [full] over [reach] pixels.
class _PullFade extends StatelessWidget {
  const _PullFade({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  static const double rest = 0.02;
  static const double full = 0.6;
  static const double reach = 140;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scroll,
      child: child,
      builder: (context, child) {
        final pull =
            scroll.hasClients && scroll.offset < 0 ? -scroll.offset : 0.0;
        final t = (pull / reach).clamp(0.0, 1.0);
        return Opacity(opacity: rest + (full - rest) * t, child: child);
      },
    );
  }
}

/// Whether the sheet shows the controller in its top row.
const bool _sheetMark = true;

/// The hub's side margin, outside the carousel.
const double _side = 16;

const double _gap = 12;

Widget _inset(Widget child) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: _side),
  child: child,
);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// A game in progress: a small piece of its artwork, its name, and a pill
/// saying whose move it is.
class _SessionRow extends ConsumerWidget {
  const _SessionRow({
    super.key,
    required this.sessionId,
    required this.gameType,
    required this.initiatorId,
    required this.definition,
    required this.onTap,
  });

  final String sessionId;
  final String gameType;
  final String? initiatorId;

  /// Null for a game this build has not been taught: a grey placeholder
  /// with its glyph.
  final GameDefinition? definition;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = watchSessionLanding(
      ref,
      sessionId: sessionId,
      initiatorId: initiatorId,
    );
    // Nothing while the state is on its way: landingAction says Play for
    // loading, which is wrong for a game already under way. Nothing either
    // when the server has not named whose move it is.
    final action =
        state.status == GameLandingStatus.loading || !state.moveKnown
            ? null
            : landingAction(state, AppLocalizations.of(context)!);
    final title =
        definition?.titleIn(AppLocalizations.of(context)!) ??
        GameText.gameName(AppLocalizations.of(context)!, gameType);

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      label:
          action == null
              ? title
              : GameText.titleAndStatus(
                AppLocalizations.of(context)!,
                title,
                action.label,
              ),
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        // Never disabled: even waiting on the partner, the game's own screen
        // shows where it stands.
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: GameTheme.raised,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 64,
                  child: GameArtwork(
                    definition: definition,
                    gameType: gameType,
                    animate: false,
                    // Small, its name beside: no fade (owner 2026-12-11).
                    flat: true,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (action != null) ...[
                        const SizedBox(height: 6),
                        _Pill(
                          boxKey: ValueKey('games-hub-pill-$sessionId'),
                          label: action.label,
                          mine: action.enabled,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: GameTheme.mutedOnGround,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Whose move it is. White with dark ink when the move is the viewer's
/// (Your turn, Join); a muted outline otherwise (waiting on the partner).
class _Pill extends StatelessWidget {
  const _Pill({required this.boxKey, required this.label, required this.mine});

  /// On the pill's own box, so a test reads its fill.
  final Key boxKey;
  final String label;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: boxKey,
      decoration: BoxDecoration(
        color: mine ? GameTheme.tile : null,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Not my move: an hourglass before the words, no outline.
            if (!mine) ...[
              // A full circle round the hourglass.
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: DarkColors.primary, width: 1.2),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.hourglass_top_rounded,
                    size: 11,
                    color: DarkColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: mine ? GameTheme.tileInk : DarkColors.primary,
                  fontSize: 11,
                  fontWeight: mine ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
