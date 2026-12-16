import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Every sentence chess shows, read from the language files. Each takes the
/// screen's `AppLocalizations` first.
///
/// A partner with no name is "your partner" ("Your partner" at the start of
/// a sentence) through [GameText.partnerLabel].
abstract final class ChessStrings {
  static String sideName(AppLocalizations l, ChessSide side) => switch (side) {
    ChessSide.white => l.games_chess_side_white,
    ChessSide.black => l.games_chess_side_black,
  };

  static String kindName(AppLocalizations l, ChessKind kind) => switch (kind) {
    ChessKind.pawn => l.games_chess_kind_pawn,
    ChessKind.knight => l.games_chess_kind_knight,
    ChessKind.bishop => l.games_chess_kind_bishop,
    ChessKind.rook => l.games_chess_kind_rook,
    ChessKind.queen => l.games_chess_kind_queen,
    ChessKind.king => l.games_chess_kind_king,
  };

  /// What a screen reader says for one square.
  ///
  /// [movingHere] is the kind of the selected piece when it can go to this
  /// square; [capturesHere] says it takes something there. An en passant
  /// capture lands on an empty square and still takes a pawn.
  static String squareLabel(
    AppLocalizations l, {
    required int square,
    ChessPiece? piece,
    bool selected = false,
    bool inCheck = false,
    ChessKind? movingHere,
    bool capturesHere = false,
  }) {
    final name = chessSquareName(square);
    if (movingHere != null) {
      if (!capturesHere) {
        return l.games_chess_squareMoveTo(kindName(l, movingHere), name);
      }
      return l.games_chess_squareMoveToCapture(
        kindName(l, movingHere),
        name,
        kindName(l, piece?.kind ?? ChessKind.pawn),
      );
    }
    if (piece == null) return l.games_chess_squareEmpty(name);
    final state =
        selected && inCheck
            ? 'both'
            : selected
            ? 'selected'
            : inCheck
            ? 'inCheck'
            : 'none';
    return l.games_chess_squareOccupied(
      sideName(l, piece.side),
      kindName(l, piece.kind),
      name,
      state,
    );
  }

  /// The sentence for a refusal the server sent with [code]: always the
  /// app's own, never the server's text. Null for a code the app does not
  /// know.
  ///
  /// English on purpose: it is the message inside a [ChessApiError], which
  /// no screen shows (screens branch on the code and say their own words).
  static String? serverRefusal(String code) => switch (code) {
    'UNAUTHORIZED' => 'Please sign in to play games.',
    'NOT_FOUND' => 'This game could not be found.',
    'FORBIDDEN' => "You don't have access to this game.",
    'RATE_LIMITED' => 'Slow down a moment.',
    'SESSION_EXPIRED' => 'This game has ended. Start a new one.',
    'GAME_OVER' => 'This game has already finished.',
    'NOT_YOUR_TURN' => 'It is not your move yet.',
    'STALE_MOVE' => 'The board has changed. Look at it again before you move.',
    'ILLEGAL_MOVE' => 'That move is not allowed.',
    'STATE_CHANGED' => 'This game has changed. Look at it again.',
    'RESIGN_INSTEAD' => 'This game has begun. You can resign or offer a draw.',
    'NO_DRAW_OFFER' => 'There is no draw offer to answer.',
    'DRAW_OFFER_OPEN' => 'A draw offer is already open.',
    'DRAW_OFFER_TOO_SOON' =>
      'Play a little more before you offer another draw.',
    'INVALID_INPUT' || 'INTERNAL_ERROR' => somethingWentWrong,
    _ => null,
  };

  /// A refusal with no sentence of its own (the message inside a
  /// [ChessApiError]; English, never shown).
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';

  static String _startName(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name, sentenceStart: true);
  static String _name(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name);

  // The game
  static String title(AppLocalizations l) => l.games_platform_name_chess;
  static String tagline(AppLocalizations l) => l.games_platform_tagline_chess;

  // Whose move
  static String yourMove(AppLocalizations l) => l.games_chess_yourMove;
  static String theirMove(AppLocalizations l, String? name) =>
      l.games_chess_theirMove(_name(l, name));
  static String youPlay(AppLocalizations l, ChessSide side) =>
      l.games_chess_youPlay(sideName(l, side));

  // The landing page
  static String captionInvited(AppLocalizations l, String? name) =>
      l.games_chess_captionInvited(_startName(l, name));
  static String captionInvitationSent(AppLocalizations l) =>
      l.games_chess_captionInvitationSent;
  static String seeLastGame(AppLocalizations l) => l.games_chess_seeLastGame;
  static String pastGames(AppLocalizations l) => l.games_chess_pastGames;
  static String tooManyGames(AppLocalizations l) => l.games_chess_tooManyGames;

  // A game that ended without a result
  static String notFoundTitle(AppLocalizations l) =>
      l.games_chess_notFoundTitle;
  static String endedUnplayedTitle(AppLocalizations l) =>
      l.games_chess_endedUnplayedTitle;
  static String endedUnplayedBody(AppLocalizations l) =>
      l.games_chess_endedUnplayedBody;
  static String endedTitle(AppLocalizations l) => l.games_chess_endedTitle;

  /// [lapsed]: nobody moved for 14 days (abandon reason inactivity).
  static String endedBody(
    AppLocalizations l,
    int moves,
    String? name, {
    bool lapsed = false,
  }) =>
      lapsed
          ? l.games_chess_endedBodyLapsed(moves)
          : l.games_chess_endedBody(moves);

  // How to play
  static List<String> howToPlay(AppLocalizations l) => [
    l.games_chess_howToPlay1,
    l.games_chess_howToPlay2,
    l.games_chess_howToPlay3,
    l.games_chess_howToPlay4,
    l.games_chess_howToPlay5,
  ];

  // The chat card
  static String cardDraw(AppLocalizations l) => l.games_chess_cardDraw;

  // Past games
  static String pastGamesEmpty(AppLocalizations l) =>
      l.games_chess_pastGamesEmpty;
  static String pastGamesFailed(AppLocalizations l) =>
      l.games_chess_pastGamesFailed;

  /// How a finished game ended, for the viewer. [youWon] null: a draw,
  /// which [reason] says (null or unknown: "A draw"). [resigned]: the loser
  /// resigned; otherwise it was checkmate.
  static String pastGameLine(
    AppLocalizations l, {
    required bool? youWon,
    required bool resigned,
    String? name,
    ChessEndReason? reason,
  }) {
    if (youWon == null) {
      return switch (reason) {
        ChessEndReason.stalemate => l.games_chess_pastDrawStalemate,
        ChessEndReason.agreement => l.games_chess_pastDrawAgreed,
        ChessEndReason.repetition => l.games_chess_pastDrawRepetition,
        ChessEndReason.seventyFiveMoves => l.games_chess_pastDraw75,
        ChessEndReason.insufficientMaterial =>
          l.games_chess_pastDrawInsufficient,
        _ => l.games_chess_pastDraw,
      };
    }
    if (resigned) {
      return youWon
          ? l.games_chess_pastResignedThem(_startName(l, name))
          : l.games_chess_pastResignedYou;
    }

    return youWon
        ? l.games_chess_pastWonMate
        : l.games_chess_pastLostMate(_startName(l, name));
  }

  /// A Past games row, for a screen reader; [date] is what the row shows,
  /// [line] its [pastGameLine].
  static String pastGameLabel(AppLocalizations l, String date, String line) =>
      l.games_chess_pastGameLabel(date, line);

  // The board in play
  static String youInCheck(AppLocalizations l) => l.games_chess_youInCheck;
  static String theyInCheck(AppLocalizations l, String? name) =>
      l.games_chess_theyInCheck(_startName(l, name));

  /// The status sentence: whose move, with the check put first when the
  /// side to move is in check.
  static String status(
    AppLocalizations l, {
    required bool mine,
    required bool inCheck,
    String? name,
  }) {
    final turn = mine ? yourMove(l) : theirMove(l, name);
    if (!inCheck) return turn;
    return '${mine ? youInCheck(l) : theyInCheck(l, name)} $turn';
  }

  /// A player's row's bold name: "You", or the partner's.
  static String you(AppLocalizations l) => l.games_chess_you;
  static String partnerRowName(AppLocalizations l, String? name) =>
      _startName(l, name);

  static String _taken(AppLocalizations l, List<ChessKind> taken) => GameText
      .joinList(l, [
        for (final kind in taken)
          l.games_chess_takenItem(kindName(l, kind)),
      ]);

  /// A player's row, for a screen reader: who, which colour, and what
  /// they have taken.
  static String playerRow(
    AppLocalizations l, {
    required bool mine,
    required ChessSide side,
    required List<ChessKind> taken,
    String? name,
  }) {
    final what = taken.isEmpty ? l.games_chess_takenNothing : _taken(l, taken);
    return mine
        ? l.games_chess_playerRowMine(sideName(l, side), what)
        : l.games_chess_playerRowTheirs(_startName(l, name), sideName(l, side), what);
  }

  /// Under the tick once a move has gone through.
  static String moveSent(AppLocalizations l) => l.games_chess_moveSent;
  static String moveNotSent(AppLocalizations l) => l.games_chess_moveNotSent;
  static String moveNotAccepted(AppLocalizations l) =>
      l.games_chess_moveNotAccepted;

  // Promotion
  static String promotionTitle(AppLocalizations l) =>
      l.games_chess_promotionTitle;
  // "a queen" held together: the label never leaves the piece's name
  // alone on its second line (Task 21).
  static String promoteTo(AppLocalizations l, ChessKind kind) =>
      l.games_chess_promoteTo(kindName(l, kind));

  // A draw offer
  static String offerDraw(AppLocalizations l) => l.games_chess_offerDraw;

  /// The question before an offer is sent: its title, and what it means.
  static String offerDrawTitle(AppLocalizations l, String? name) =>
      l.games_chess_offerDrawTitle(_name(l, name));
  static String offerDrawBody(AppLocalizations l) =>
      l.games_chess_offerDrawBody;

  /// In place of Offer a draw while my offer is open.
  static String drawOffered(AppLocalizations l, String? name) =>
      l.games_chess_drawOffered(_startName(l, name));

  /// In place of my offer's sentence once the partner has kept playing
  /// (Keep playing, or a move), while that position stands (review M1).
  static String drawDeclined(AppLocalizations l, String? name) =>
      l.games_chess_drawDeclined(_startName(l, name));

  /// The partner's open offer, under the status sentence and the line.
  static String drawOfferFrom(AppLocalizations l, String? name) =>
      l.games_chess_drawOfferFrom(_startName(l, name));
  static String acceptDraw(AppLocalizations l) => l.games_chess_acceptDraw;
  static String declineDraw(AppLocalizations l) => l.games_chess_declineDraw;
  static String drawTooSoon(AppLocalizations l) => l.games_chess_drawTooSoon;
  static String drawNotSent(AppLocalizations l) => l.games_chess_drawNotSent;

  /// An offer confirmed after the partner had moved: the server took no
  /// offer for the old position (review M4).
  static String drawOfferStale(AppLocalizations l) =>
      l.games_chess_drawOfferStale;

  // The result

  /// The word spelled in tiles on the result.
  static String resultWord(AppLocalizations l, ChessEndReason reason) =>
      switch (reason) {
        ChessEndReason.checkmate => l.games_chess_resultWordCheckmate,
        ChessEndReason.resignation => l.games_chess_resultWordResigned,
        ChessEndReason.stalemate => l.games_chess_resultWordStalemate,
        ChessEndReason.agreement ||
        ChessEndReason.repetition ||
        ChessEndReason.seventyFiveMoves ||
        ChessEndReason.insufficientMaterial => l.games_chess_resultWordDraw,
      };

  /// The result's headline, for the viewer. [viewerWon] is null for a draw
  /// (and, defensively, for a win by neither partner); [viewerToMove] says
  /// whose stalemate it is.
  static String resultHeadline(
    AppLocalizations l, {
    required ChessEndReason reason,
    required bool? viewerWon,
    required bool viewerToMove,
    String? name,
  }) {
    switch (reason) {
      case ChessEndReason.checkmate:
        if (viewerWon == null) return l.games_chess_resultCheckmate;
        return viewerWon
            ? l.games_chess_resultCheckmateWon
            : l.games_chess_resultCheckmateLost(_startName(l, name));
      case ChessEndReason.resignation:
        if (viewerWon == null) return resultOver(l);
        return viewerWon
            ? l.games_chess_resultResignedWon(_startName(l, name))
            : l.games_chess_resultResignedLost(_name(l, name));
      case ChessEndReason.stalemate:
        return viewerToMove
            ? l.games_chess_resultStalemateMine
            : l.games_chess_resultStalemateTheirs(_name(l, name));
      case ChessEndReason.agreement:
        return l.games_chess_resultAgreed;
      case ChessEndReason.repetition:
        return l.games_chess_resultRepetition;
      case ChessEndReason.seventyFiveMoves:
        return l.games_chess_result75;
      case ChessEndReason.insufficientMaterial:
        return l.games_chess_resultInsufficient;
    }
  }

  /// [text] with its last two words held on one line by a no-break space:
  /// a large headline never leaves one word alone on its last line
  /// ("Checkmate. You / won."). For the eye only; a screen reader reads
  /// the space as any other.
  static String lastWordsTogether(String text) {
    final at = text.lastIndexOf(' ');
    if (at <= 0) return text;
    return '${text.substring(0, at)} ${text.substring(at + 1)}';
  }

  /// A completed game whose reason this app does not know (a newer
  /// server): its headline and tile word.
  static String resultOver(AppLocalizations l) => l.games_chess_resultOver;
  static String resultOverWord(AppLocalizations l) =>
      l.games_chess_resultWordOver;

  /// Under the final position; [moves] is full moves, (ply + 1) ~/ 2.
  static String movesPlayed(AppLocalizations l, int moves) =>
      l.games_chess_movesPlayed(moves);

  // Leaving a game in play (Decision 7): End game before two half-moves,
  // Resign after.
  static String endGame(AppLocalizations l) => l.games_chess_endGame;

  /// End game's question: its title, and what it means.
  static String endGameTitle(AppLocalizations l) => l.games_chess_endGameTitle;
  static String endGameBody(AppLocalizations l) => l.games_chess_endGameBody;
  static String resign(AppLocalizations l) => l.games_chess_resign;

  /// Resign's question: its title, and what it means.
  static String resignTitle(AppLocalizations l) => l.games_chess_resignTitle;
  static String resignBody(AppLocalizations l, String? name) =>
      l.games_chess_resignBody(_name(l, name));
  static String keepPlaying(AppLocalizations l) => l.games_chess_keepPlaying;
  static String leaveFailed(AppLocalizations l) => l.games_chess_leaveFailed;

  // The invitation
  static String inviteYouAreWhite(AppLocalizations l) =>
      l.games_chess_inviteYouAreWhite;
  static String inviteYouAreBlack(AppLocalizations l, String? name) =>
      l.games_chess_inviteYouAreBlack(_startName(l, name));
  static String inviteNoClock(AppLocalizations l) =>
      l.games_chess_inviteNoClock;
  static String inviteShowsMoves(AppLocalizations l) =>
      l.games_chess_inviteShowsMoves;
  static String inviteSentHeading(AppLocalizations l, String? name) =>
      l.games_chess_inviteSentHeading(_name(l, name));
  static String inviteHeading(AppLocalizations l, String? name) =>
      l.games_chess_inviteHeading(_startName(l, name));
  static String inviteNote(AppLocalizations l) => l.games_chess_inviteNote;
  static String inviteWaitingForYou(AppLocalizations l) =>
      l.games_chess_inviteWaitingForYou;
  static String join(AppLocalizations l) => GameText.join(l);
  static String notNow(AppLocalizations l) => l.games_chess_notNow;
  static String cancelInvitation(AppLocalizations l) =>
      l.games_chess_cancelInvitation;
  static String joinFailed(AppLocalizations l) => l.games_chess_joinFailed;

  // Teaching (Task 17): the line under the status sentence says why a
  // touch did nothing.

  /// How [kind] moves: one sentence, the pieces sheet's too.
  static String shape(AppLocalizations l, ChessKind kind) => switch (kind) {
    ChessKind.pawn => l.games_chess_shapePawn,
    ChessKind.knight => l.games_chess_shapeKnight,
    ChessKind.bishop => l.games_chess_shapeBishop,
    ChessKind.rook => l.games_chess_shapeRook,
    ChessKind.queen => l.games_chess_shapeQueen,
    ChessKind.king => l.games_chess_shapeKing,
  };

  /// Why the picked-up [piece] cannot go where it was touched to.
  static String refusal(
    AppLocalizations l,
    ChessRefusal reason,
    ChessKind piece,
  ) => switch (reason) {
    ChessRefusal.shape => shape(l, piece),
    ChessRefusal.blocked => l.games_chess_refusalBlocked,
    ChessRefusal.pawnStraightCapture => l.games_chess_refusalPawnStraightCapture,
    ChessRefusal.pawnDiagonalNeedsCapture =>
      l.games_chess_refusalPawnDiagonalNeedsCapture,
    ChessRefusal.pawnDoubleStep => l.games_chess_refusalPawnDoubleStep,
    ChessRefusal.leavesKingInCheck => l.games_chess_refusalLeavesKingInCheck,
    ChessRefusal.kingIntoCheck => l.games_chess_refusalKingIntoCheck,
    ChessRefusal.mustAnswerCheck => l.games_chess_refusalMustAnswerCheck,
    ChessRefusal.castleNoRight => l.games_chess_refusalCastleNoRight,
    ChessRefusal.castleOutOfCheck => l.games_chess_refusalCastleOutOfCheck,
    ChessRefusal.castleBlocked => l.games_chess_refusalCastleBlocked,
    ChessRefusal.castleThroughCheck => l.games_chess_refusalCastleThroughCheck,
  };

  /// One of my pieces, touched, that has no move.
  static String nowhereToGo(
    AppLocalizations l,
    ChessKind piece, {
    required bool inCheck,
  }) =>
      inCheck
          ? l.games_chess_nowhereInCheck(kindName(l, piece))
          : l.games_chess_nowhereToGo(kindName(l, piece));

  /// One of the partner's pieces, touched with nothing picked up.
  static String partnersPiece(AppLocalizations l, String? name) =>
      l.games_chess_partnersPiece(_name(l, name));

  // The setting (Decision 13).
  static String showMoves(AppLocalizations l) => l.games_chess_showMoves;
  static String showMovesBody(AppLocalizations l) =>
      l.games_chess_showMovesBody;

  // How the pieces move.
  static String piecesTitle(AppLocalizations l) => l.games_chess_piecesTitle;

  /// A piece's name on the sheet: "Pawn".
  static String pieceTitle(AppLocalizations l, ChessKind kind) =>
      switch (kind) {
        ChessKind.pawn => l.games_chess_pieceTitle_pawn,
        ChessKind.knight => l.games_chess_pieceTitle_knight,
        ChessKind.bishop => l.games_chess_pieceTitle_bishop,
        ChessKind.rook => l.games_chess_pieceTitle_rook,
        ChessKind.queen => l.games_chess_pieceTitle_queen,
        ChessKind.king => l.games_chess_pieceTitle_king,
      };

  /// The sheet's entries after the six pieces.
  static List<({String title, String body})> piecesEntries(
    AppLocalizations l,
  ) => [
    (
      title: l.games_chess_entryCheckTitle,
      body: l.games_chess_entryCheckBody,
    ),
    (
      title: l.games_chess_entryCheckmateTitle,
      body: l.games_chess_entryCheckmateBody,
    ),
    (
      title: l.games_chess_entryCastlingTitle,
      body: l.games_chess_entryCastlingBody,
    ),
    (
      title: l.games_chess_entryPassingTitle,
      body: l.games_chess_entryPassingBody,
    ),
    (
      title: l.games_chess_entryPromotionTitle,
      body: l.games_chess_entryPromotionBody,
    ),
    (
      title: l.games_chess_entryDrawsTitle,
      body: l.games_chess_entryDrawsBody,
    ),
  ];

  // The first-game tutorial.
  static String coachSide(AppLocalizations l, ChessSide side, String? name) =>
      side == ChessSide.white
          ? l.games_chess_coachSideWhite
          : l.games_chess_coachSideBlack(_name(l, name));
  static String coachTouch(AppLocalizations l) => l.games_chess_coachTouch;
  static String coachWhy(AppLocalizations l) => l.games_chess_coachWhy;
  static String coachHelp(AppLocalizations l) => l.games_chess_coachHelp;

  // The partner's last move, replayed, and the move list (Task 18).

  /// [move] played from [before], said in one sentence (two with
  /// [givesCheck]): [mine] says "You"/"Your", else the partner's [name] or
  /// "Your partner".
  static String moveSentence(
    AppLocalizations l,
    ChessPosition before,
    ChessMove move, {
    required bool mine,
    String? name,
    required bool givesCheck,
  }) {
    final who = _startName(l, name);
    final them = _name(l, name);
    final to = chessSquareName(move.to);
    final kind = kindName(l, move.piece);
    final String said;
    if (move.isCastle) {
      said =
          move.isCastleKingSide
              ? (mine
                  ? l.games_chess_castledKingMine
                  : l.games_chess_castledKingTheirs(who))
              : (mine
                  ? l.games_chess_castledQueenMine
                  : l.games_chess_castledQueenTheirs(who));
    } else if (move.promotion != null && move.captured != null) {
      // A promotion that captures: both, in one sentence.
      said =
          mine
              ? l.games_chess_promoCaptureMine(
                them,
                kindName(l, move.captured!),
                to,
                kindName(l, move.promotion!),
              )
              : l.games_chess_promoCaptureTheirs(
                who,
                kindName(l, move.captured!),
                to,
                kindName(l, move.promotion!),
              );
    } else if (move.promotion != null) {
      said =
          mine
              ? l.games_chess_promoMine(kindName(l, move.promotion!))
              : l.games_chess_promoTheirs(who, kindName(l, move.promotion!));
    } else if (move.isEnPassant) {
      said =
          mine
              ? l.games_chess_passingMine(them)
              : l.games_chess_passingTheirs(who);
    } else if (move.captured != null) {
      said =
          mine
              ? l.games_chess_tookMine(
                kind,
                them,
                kindName(l, move.captured!),
                to,
              )
              : l.games_chess_tookTheirs(
                who,
                kind,
                kindName(l, move.captured!),
                to,
              );
    } else {
      said =
          mine
              ? l.games_chess_movedMine(kind, to)
              : l.games_chess_movedTheirs(who, kind, to);
    }
    if (!givesCheck) return said;
    return '$said ${mine ? theyInCheck(l, name) : youInCheck(l)}';
  }

  /// [move] played from [before] in a few words, for the move list's
  /// screen-reader label: "knight to f3", "pawn takes pawn on d5",
  /// "castles on the king's side". The parts [moveSentence] says.
  static String moveWords(
    AppLocalizations l,
    ChessPosition before,
    ChessMove move, {
    required bool givesCheck,
  }) {
    final to = chessSquareName(move.to);
    final kind = kindName(l, move.piece);
    final String words;
    if (move.isCastle) {
      words =
          move.isCastleKingSide
              ? l.games_chess_wordsCastleKing
              : l.games_chess_wordsCastleQueen;
    } else if (move.isEnPassant) {
      words = l.games_chess_wordsPassing;
    } else {
      final taken = move.captured;
      final promotion = move.promotion;
      if (taken == null) {
        words =
            promotion == null
                ? l.games_chess_wordsMove(kind, to)
                : l.games_chess_wordsMovePromo(
                  kind,
                  to,
                  kindName(l, promotion),
                );
      } else {
        words =
            promotion == null
                ? l.games_chess_wordsTakes(kind, kindName(l, taken), to)
                : l.games_chess_wordsTakesPromo(
                  kind,
                  kindName(l, taken),
                  to,
                  kindName(l, promotion),
                );
      }
    }
    return givesCheck ? l.games_chess_wordsCheck(words) : words;
  }

  static String seeMoves(AppLocalizations l) => l.games_chess_seeMoves;

  /// Under the move list's header: what the letters mean (final review
  /// M6). The rows read in words to a screen reader, so this is visual.
  static String movesKey(AppLocalizations l) => l.games_chess_movesKey;
  static String movesTitle(AppLocalizations l) => l.games_chess_movesTitle;
  static String noMovesYet(AppLocalizations l) => l.games_chess_noMovesYet;

  /// The move list's header: who plays White.
  static String whiteIs(
    AppLocalizations l, {
    required bool mine,
    String? name,
  }) =>
      mine
          ? l.games_chess_whiteIsMine
          : l.games_chess_whiteIsTheirs(_startName(l, name));

  /// One row of the move list, for a screen reader: [white] and [black]
  /// are [moveWords]; [black] null while Black has not answered. [newest]:
  /// the game's newest move is in this row, and it is said.
  static String moveRow(
    AppLocalizations l,
    int number,
    String white,
    String? black, {
    bool newest = false,
  }) {
    final row =
        black == null
            ? l.games_chess_moveRowWhite(number, white)
            : l.games_chess_moveRowBoth(number, white, black);
    return newest ? '$row ${newestMove(l)}' : row;
  }

  /// Said after the row that holds the game's newest move.
  static String newestMove(AppLocalizations l) => l.games_chess_newestMove;
}
