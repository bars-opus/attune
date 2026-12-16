import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_panel.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_backdrop.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The page every game opens on.
///
/// The game's artwork across the top, full bleed under the status bar, with
/// the back and how-to-play buttons over it; then a panel in the game's
/// colour overlapping it, holding the name, the tagline, how often the two
/// of you have played, one button, the ways to play, and the other games.
/// It scrolls as a whole, so the largest text size reaches everything
/// instead of overflowing.
class GameLandingScreen extends StatelessWidget {
  const GameLandingScreen({
    super.key,
    required this.definition,
    required this.state,
    this.entries = const <GameEntry>[],
    this.onPrimary,
    this.onRemind,
    this.onBack,
    this.onHowToPlay,
    this.busy = false,
    this.stats,
    this.moreGames = const [],
    this.onOpenGame,
    this.plusFor,
  });

  final GameDefinition definition;
  final GameLandingState state;

  /// The rows under the button. Empty shows no list.
  final List<GameEntry> entries;

  /// Called when the button is pressed. Never called while it is disabled:
  /// waiting, loading or coming soon.
  final VoidCallback? onPrimary;

  final VoidCallback? onRemind;
  final VoidCallback? onBack;
  final VoidCallback? onHowToPlay;

  /// Something the button or a row asked for is still running: the button
  /// shows it is busy, and it, the rows and the reminder take no taps.
  final bool busy;

  /// How often the two of you have played. Null, loading or failed shows
  /// no stats row.
  final AsyncValue<GamePlayStats>? stats;

  /// The other games, as small cards at the foot of the page. Empty shows
  /// no More games.
  final List<GameDefinition> moreGames;

  final void Function(GameDefinition definition)? onOpenGame;

  /// Whether a More games card carries the Plus mark, by the hub's rule.
  final bool Function(GameDefinition definition)? plusFor;

  /// How tall the artwork is under the status bar, on a phone tall enough.
  static const double artHeight = 300;

  /// How far the panel comes up over the artwork, and its corners.
  static const double overlap = GameArtPanel.overlap;

  /// The art's height on a screen [screenHeight] tall: [artHeight], or less
  /// on a short phone, so the button is not pushed out of reach.
  /// Whole pixels, so everything under it sits on the pixel grid.
  static double artHeightFor(double screenHeight) =>
      math.min(artHeight, (screenHeight * 0.45).floorToDouble());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final action = landingAction(state, l);
    final showRemind =
        state.status == GameLandingStatus.waiting &&
        state.canRemind &&
        onRemind != null;
    final media = MediaQuery.of(context);
    final topInset = media.padding.top;
    final art = topInset + artHeightFor(media.size.height);
    // A failed read shows nothing, even with an older count kept from
    // before it; a re-read on its way keeps the count it had.
    final read = stats;
    final played = read == null || read.hasError ? null : read.valueOrNull;

    return Scaffold(
      backgroundColor: GameTheme.ground,
      body: GameBackdrop(
        theme: definition.theme,
        child: _StretchScroll(
          art: art,
          topInset: topInset,
          bottom: 24 + media.padding.bottom,
          artwork: (scroll) => GameArtwork(
            definition: definition,
            // Pulled down at the top, the sample grows with the pull.
            pullScroll: scroll,
            // The sample keeps clear of the status bar and the round
            // buttons above it, and of the panel's edge below.
            placeholderInsets: EdgeInsets.only(
              top: topInset + 48,
              bottom: overlap,
            ),
          ),
          panel: GameArtPanel(
                    key: const ValueKey('game-landing-panel'),
                    theme: definition.theme,
                    children: [
                      GameContentWidth(
                        maxWidth: ContentWidth.form,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  definition.titleIn(l),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    height: 1.08,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                definition.taglineIn(l),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: GameTheme.mutedOnGround,
                                  fontSize: 16,
                                ),
                              ),
                              // The stats on the left, the game's category
                              // at the far right of the same line.
                              const SizedBox(height: 32),
                              Row(
                                children: [
                                  Expanded(
                                    child:
                                        played != null
                                            ? _StatsRow(stats: played)
                                            : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: 12),
                                  _CategoryChip(definition.collectionIn(l)),
                                ],
                              ),
                              const SizedBox(height: 28),
                              GamePrimaryButton(
                                label: action.label,
                                icon: action.icon,
                                onTap: action.enabled ? onPrimary : null,
                                busy: busy,
                              ),
                              if (state.captionFor(l) != null) ...[
                                const SizedBox(height: 16),
                                Text(
                                  state.captionFor(l)!.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: GameTheme.mutedOnGround,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                              if (showRemind) ...[
                                const SizedBox(height: 12),
                                GameSecondaryButton(
                                  label: GameText.remind(AppLocalizations.of(context)!),
                                  onTap: busy ? null : onRemind,
                                ),
                              ],
                              // The same room under the button (and its
                              // line, when there is one) as above the stats.
                              const SizedBox(height: 32),
                              if (entries.isNotEmpty) ...[
                                const Divider(
                                  height: 1,
                                  color: GameTheme.hairline,
                                ),
                                for (var i = 0; i < entries.length; i++)
                                  _EntryRow(
                                    // A game whose rows carry their own
                                    // numbers leaves them unnumbered.
                                    number:
                                        definition.numberedRows ? i + 1 : null,
                                    entry: entries[i],
                                    enabled: !busy,
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (moreGames.isNotEmpty)
                        GameContentWidth(
                          maxWidth: ContentWidth.form,
                          child: _MoreGames(
                            games: moreGames,
                            onOpen: onOpenGame,
                            plusFor: plusFor,
                          ),
                        ),
                    ],
                  ),
          buttons: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GameRoundButton(
                        icon: circleBackIcon(context),
                        semanticLabel: GameText.back(AppLocalizations.of(context)!),
                        onTap: onBack ?? () => leaveGameScreen(context),
                      ),
                      if (onHowToPlay != null)
                        GameRoundButton(
                          icon: Icons.question_mark_rounded,
                          semanticLabel: GameText.howToPlay(AppLocalizations.of(context)!),
                          onTap: onHowToPlay,
                        ),
                    ],
                  ),
        ),
      ),
    );
  }
}

/// The page's scroll, as on the days-together page: pulled down at the top,
/// the artwork stretches with the pull; scrolled up, the artwork stays put
/// and draws back (fading, a little smaller) as the panel slides up over
/// it, until the panel meets the round buttons. The panel is at least that
/// tall, so the artwork can always go all the way. The round buttons stay
/// where they are.
class _StretchScroll extends StatefulWidget {
  const _StretchScroll({
    required this.art,
    required this.topInset,
    required this.bottom,
    required this.artwork,
    required this.panel,
    required this.buttons,
  });

  /// The artwork's resting height, status bar included.
  final double art;
  final double topInset;

  /// Space under the panel's last row.
  final double bottom;
  /// The artwork, given the page's scroll so its sample can grow with a
  /// pull.
  final Widget Function(ScrollController scroll) artwork;
  final Widget panel;
  final Widget buttons;

  @override
  State<_StretchScroll> createState() => _StretchScrollState();
}

class _StretchScrollState extends State<_StretchScroll> {
  final _scroll = ScrollController();

  /// Where the panel stops: under the round buttons.
  double get _ceiling => widget.topInset + 8 + 48 + 8;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.art - GameLandingScreen.overlap;
    final drawBack = math.max(1.0, rest - _ceiling);
    return LayoutBuilder(
      builder: (context, box) {
        return Stack(
          children: [
            AnimatedBuilder(
              animation: _scroll,
              builder: (context, artwork) {
                final offset = _scroll.hasClients ? _scroll.offset : 0.0;
                // Pulled down: taller by the pull, from the top.
                final stretch = offset < 0 ? -offset : 0.0;
                final p = (math.max(0.0, offset) / drawBack).clamp(0.0, 1.0);
                return Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: widget.art + stretch,
                  child: Opacity(
                    opacity: 1 - p,
                    child: Transform.scale(
                      scale: 1 - 0.08 * p,
                      alignment: Alignment.topCenter,
                      child: artwork,
                    ),
                  ),
                );
              },
              child: widget.artwork(_scroll),
            ),
            ListView(
              key: const ValueKey('game-landing-scroll'),
              controller: _scroll,
              // Elastic at the top on every phone: the pull stretches the
              // artwork.
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: rest),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0.0, box.maxHeight - _ceiling),
                  ),
                  child: widget.panel,
                ),
                SizedBox(height: widget.bottom),
              ],
            ),
            Positioned(
              top: widget.topInset + 8,
              left: 16,
              right: 16,
              child: widget.buttons,
            ),
          ],
        );
      },
    );
  }
}

/// How often the two of you have played, and when you last did. "Not played
/// yet", with no date, before the first game.
/// The game's category, in a round outline.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('game-landing-category'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: GameTheme.mutedOnGround.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            color: GameTheme.mutedOnGround,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final GamePlayStats stats;

  @override
  Widget build(BuildContext context) {
    final last = stats.lastPlayed;
    return Wrap(
      spacing: 20,
      runSpacing: 8,
      children: [
        _Stat(
          icon: Icons.sports_esports_rounded,
          text:
              stats.played == 0
                  ? GameText.notPlayedYet(AppLocalizations.of(context)!)
                  : GameText.playedTimes(AppLocalizations.of(context)!, stats.played),
        ),
        if (stats.played > 0 && last != null)
          _Stat(
            icon: Icons.calendar_today_rounded,
            text: GameText.lastPlayedOn(AppLocalizations.of(context)!, MyDateFormat.toDayMonth(last)),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: GameTheme.mutedOnGround),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// The other games, as small art cards in a row that scrolls sideways.
class _MoreGames extends StatelessWidget {
  const _MoreGames({
    required this.games,
    required this.onOpen,
    required this.plusFor,
  });

  final List<GameDefinition> games;
  final void Function(GameDefinition definition)? onOpen;
  final bool Function(GameDefinition definition)? plusFor;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('game-landing-more-games'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
          child: Semantics(
            header: true,
            child: Text(
              GameText.moreGames(AppLocalizations.of(context)!),
              // As the hub's category headings.
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        GameCardRow(
          padding: 24,
          cards: [
            for (final definition in games)
              GameHubCard(
                key: ValueKey('game-landing-more-${definition.gameType}'),
                definition: definition,
                compact: true,
                plus: plusFor?.call(definition) ?? false,
                onTap: onOpen == null ? null : () => onOpen!(definition),
              ),
          ],
        ),
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.number,
    required this.entry,
    required this.enabled,
  });

  /// Said before the title ("1. …"); null says the title alone.
  final int? number;
  final GameEntry entry;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final onTap = enabled ? entry.onTap : null;
    // A row the game left without a tap is drawn dimmed, through the
    // colour as the disabled button is, not through an Opacity widget. A
    // row only waiting out another tap's start keeps its look: that wait
    // is over within moments.
    final inert = entry.onTap == null;

    return Column(
      children: [
        Semantics(
          container: true,
          button: true,
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap == null ? null : () => onTap(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color:
                          inert
                              ? GameTheme.tile.withValues(alpha: 0.45)
                              : GameTheme.tile,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(
                      dimension: 30,
                      child: Icon(
                        Icons.sports_esports_rounded,
                        color: GameTheme.tileInk,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          number == null
                              ? entry.title
                              : GameText.entryNumber(AppLocalizations.of(context)!, number!, entry.title),
                          style: TextStyle(
                            // A live row keeps the ground's own ink.
                            color: inert ? GameTheme.mutedOnGround : null,
                            fontSize: 17,
                          ),
                        ),
                        if (entry.subtitle != null)
                          Text(
                            entry.subtitle!,
                            style: const TextStyle(
                              color: GameTheme.mutedOnGround,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (entry.trailing != null) ...[
                    const SizedBox(width: 12),
                    entry.trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1, color: GameTheme.hairline),
      ],
    );
  }
}
