import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/platform/shell/game_art_panel.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:flutter/material.dart';

/// One fact about the game on offer, as a chip: its tone, how long it
/// takes, how many rounds.
typedef GameInviteFact = ({IconData icon, String label});

/// A game invitation, at either end of it: the partner's ("Ama invited you
/// to play", with the answer) and the sender's ("Invitation sent to Ama",
/// with Cancel).
///
/// The game's own artwork fills the page from the top, as on its landing
/// page and hub card; a panel docked at the foot comes up over it, holding
/// who is waiting, the game's name, what was sent, the facts as chips, an
/// optional [note], and the game's [actions]. The panel is only as tall as
/// what it holds, so on a tall screen the art takes the rest and nothing
/// floats in an empty page. On a short screen with large text, the words
/// scroll inside the panel and the actions stay pinned and whole.
class GameInviteScreen extends StatelessWidget {
  const GameInviteScreen({
    super.key,
    required this.definition,
    required this.status,
    required this.heading,
    required this.actions,
    this.facts = const [],
    this.message,
    this.note,
    this.onBack,
    this.onSettings,
  });

  final GameDefinition definition;

  /// A few words in the pill with the breathing mark: who is waiting on
  /// whom ("Waiting for you").
  final String status;

  /// Under the game's name: what happened ("Ama invited you to play").
  final String heading;

  /// The game's buttons, pinned at the foot of the panel.
  final Widget actions;

  final List<GameInviteFact> facts;

  /// A sentence or two under the heading, in the muted ink: how the game
  /// goes, or what happens next. Null shows none.
  final String? message;

  /// A line that must be read before answering (the adult-content check),
  /// on a card of its own above the actions. Null shows none.
  final String? note;

  /// Null leaves the game's screen.
  final VoidCallback? onBack;

  /// Null opens the game's settings, as on every game screen.
  final VoidCallback? onSettings;

  /// The least art kept above the panel under the round buttons, so the
  /// game is still seen when the panel is at its tallest.
  static const double minArtBelowButtons = 40;

  /// The gap left between the bottom of the scene's subject and the
  /// panel's rounded edge.
  static const double artGapAbovePanel = 40;

  /// How far a scene's subject reaches below its focus, in units: This or
  /// That's cards reach the furthest (about 0.56), the envelopes less.
  static const double subjectReach = 0.55;

  /// How far down a drawn scene moves in an art box of [size] (the box runs
  /// under the panel by [GameArtPanel.overlap]), so its subject sits just
  /// above the panel instead of up under the status bar, with a tall empty
  /// band beneath it (owner 2026-12-13). Never up: a short screen keeps it
  /// where it is.
  static double sceneShiftToPanel(Size size) {
    final frame = GameArtFrame(size);
    if (frame.small) return 0;
    final panelEdge = size.height - GameArtPanel.overlap;
    final subjectBottom = frame.focus.dy + frame.unit * subjectReach;
    return math.max(0, panelEdge - artGapAbovePanel - subjectBottom);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final topInset = media.padding.top;
    // Where the round buttons end: the panel never comes above this, plus
    // a strip of art.
    final buttonsBottom = topInset + 8 + 48;

    final panel = GameArtPanel(
      key: const ValueKey('game-invite-panel'),
      theme: definition.theme,
      children: [
        Flexible(
          child: SingleChildScrollView(
            key: const ValueKey('game-invite-scroll'),
            child: GameContentWidth(
              maxWidth: ContentWidth.form,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: _Words(
                  definition: definition,
                  status: status,
                  heading: heading,
                  message: message,
                  facts: facts,
                  note: note,
                ),
              ),
            ),
          ),
        ),
        GameContentWidth(
          maxWidth: ContentWidth.form,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              0,
              24,
              12 + math.max(media.padding.bottom, 8),
            ),
            child: actions,
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: GameTheme.ground,
      body: CustomMultiChildLayout(
        delegate: _InviteLayout(
          panelCeiling: buttonsBottom + minArtBelowButtons,
          buttonsTop: topInset + 8,
        ),
        children: [
          LayoutId(
            id: _Slot.art,
            child: LayoutBuilder(
              builder:
                  (context, box) => GameArtwork(
                    definition: definition,
                    sceneShift: sceneShiftToPanel(box.biggest),
                    // The sample keeps clear of the status bar and the round
                    // buttons above it, and of the panel's edge below.
                    placeholderInsets: EdgeInsets.only(
                      top: topInset + 48,
                      bottom: GameArtPanel.overlap,
                    ),
                  ),
            ),
          ),
          LayoutId(id: _Slot.panel, child: panel),
          LayoutId(
            id: _Slot.buttons,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GameRoundButton(
                  icon: circleBackIcon(context),
                  semanticLabel: GameText.back(AppLocalizations.of(context)!),
                  onTap: onBack ?? () => leaveGameScreen(context),
                ),
                GameRoundButton(
                  icon: Icons.settings_rounded,
                  semanticLabel: GameText.settings(AppLocalizations.of(context)!),
                  onTap:
                      onSettings ??
                      () => openGameSettings(context, definition: definition),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _Slot { art, panel, buttons }

/// The panel first, docked at the foot and only as tall as it needs (never
/// above [panelCeiling]); the art from the top down to under the panel's
/// rounded edge; the round buttons over the art.
class _InviteLayout extends MultiChildLayoutDelegate {
  _InviteLayout({required this.panelCeiling, required this.buttonsTop});

  final double panelCeiling;
  final double buttonsTop;

  @override
  void performLayout(Size size) {
    final panel = layoutChild(
      _Slot.panel,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: math.max(0, size.height - panelCeiling),
      ),
    );
    final panelTop = size.height - panel.height;
    positionChild(_Slot.panel, Offset(0, panelTop));

    final artHeight = math.min(size.height, panelTop + GameArtPanel.overlap);
    layoutChild(
      _Slot.art,
      BoxConstraints.tightFor(width: size.width, height: artHeight),
    );
    positionChild(_Slot.art, Offset.zero);

    layoutChild(
      _Slot.buttons,
      BoxConstraints.tightFor(width: math.max(0, size.width - 32)),
    );
    positionChild(_Slot.buttons, Offset(16, buttonsTop));
  }

  @override
  bool shouldRelayout(_InviteLayout old) =>
      old.panelCeiling != panelCeiling || old.buttonsTop != buttonsTop;
}

/// Everything above the actions: who is waiting, the game, what was sent,
/// the facts, the note.
class _Words extends StatelessWidget {
  const _Words({
    required this.definition,
    required this.status,
    required this.heading,
    required this.message,
    required this.facts,
    required this.note,
  });

  final GameDefinition definition;
  final String status;
  final String heading;
  final String? message;
  final List<GameInviteFact> facts;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    final message = this.message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _StatusPill(status)),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            definition.titleIn(AppLocalizations.of(context)!),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          heading,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 8),
          Text(
            message,
            key: const ValueKey('game-invite-message'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.mutedOnGround,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
        if (facts.isNotEmpty) ...[
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [for (final fact in facts) _FactChip(fact)],
          ),
        ],
        if (note != null) ...[const SizedBox(height: 20), _NoteCard(note)],
      ],
    );
  }
}

/// The breathing mark and who is waiting, in a soft pill: the invite is
/// live, someone is on the other end of it. The mark is still under Reduce
/// Motion.
class _StatusPill extends StatelessWidget {
  const _StatusPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('game-invite-status'),
      decoration: BoxDecoration(
        color: GameTheme.onGround.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 14, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(
              child: SizedBox(
                height: 24,
                child: Center(child: GameWaitingMark()),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: GameTheme.onGround,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One fact, in a round outline, as the landing page's category chip.
class _FactChip extends StatelessWidget {
  const _FactChip(this.fact);

  final GameInviteFact fact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: GameTheme.mutedOnGround.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(fact.icon, size: 16, color: GameTheme.onGround),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                fact.label,
                style: const TextStyle(
                  color: GameTheme.onGround,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A line to read before answering, on a raised card.
class _NoteCard extends StatelessWidget {
  const _NoteCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('game-invite-note'),
      decoration: BoxDecoration(
        color: GameTheme.raised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: GameTheme.onGround,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: GameTheme.onGround,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
