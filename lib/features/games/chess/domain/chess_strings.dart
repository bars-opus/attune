import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/platform/game_strings.dart';

/// Every sentence chess shows. This task adds the square labels a screen
/// reader speaks; later tasks add the rest.
abstract final class ChessStrings {
  static String sideName(ChessSide side) => switch (side) {
    ChessSide.white => 'White',
    ChessSide.black => 'Black',
  };

  static String kindName(ChessKind kind) => switch (kind) {
    ChessKind.pawn => 'pawn',
    ChessKind.knight => 'knight',
    ChessKind.bishop => 'bishop',
    ChessKind.rook => 'rook',
    ChessKind.queen => 'queen',
    ChessKind.king => 'king',
  };

  /// What a screen reader says for one square.
  ///
  /// [movingHere] is the kind of the selected piece when it can go to this
  /// square; [capturesHere] says it takes something there. An en passant
  /// capture lands on an empty square and still takes a pawn.
  static String squareLabel({
    required int square,
    ChessPiece? piece,
    bool selected = false,
    bool inCheck = false,
    ChessKind? movingHere,
    bool capturesHere = false,
  }) {
    final name = chessSquareName(square);
    if (movingHere != null) {
      final move = 'Move ${kindName(movingHere)} to $name';
      if (!capturesHere) return move;
      return '$move and capture the ${kindName(piece?.kind ?? ChessKind.pawn)}';
    }
    if (piece == null) return '$name, empty';
    final label = '${sideName(piece.side)} ${kindName(piece.kind)} on $name';
    return [
      label,
      if (selected) 'selected',
      if (inCheck) 'in check',
    ].join(', ');
  }

  /// The sentence for a refusal the server sent with [code]: always the
  /// app's own, never the server's text. Null for a code the app does not
  /// know.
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

  /// A refusal with no sentence of its own.
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';

  static String _startName(String? name) =>
      GameStrings.partnerLabel(name, sentenceStart: true);

  // The game
  static const String title = 'Chess';
  static const String tagline =
      'The old game of kings, a move whenever you have a minute';

  // Whose move
  static const String yourMove = 'It is your move.';
  static String theirMove(String? name) =>
      'It is ${GameStrings.partnerLabel(name)}\'s move.';
  static String youPlay(ChessSide side) => 'You play ${sideName(side)}.';

  // The landing page
  static String captionInvited(String? name) =>
      '${_startName(name)} started a game';
  static const String captionInvitationSent = 'Invitation sent';
  static const String seeLastGame = 'See the last game';
  static const String pastGames = 'Past games';
  static const String tooManyGames =
      'That is enough new games for now. Try again in a little\u00A0while.';

  // A game that ended without a result
  static const String notFoundTitle =
      'This game of chess could not be\u00A0found.';
  static const String endedUnplayedTitle =
      'This game of chess ended before it was\u00A0played.';
  static const String endedUnplayedBody =
      'Start a new one from Chess whenever you\u00A0like.';
  static const String endedTitle =
      'This game of chess ended before it was\u00A0finished.';
  /// [lapsed]: nobody moved for 14 days (abandon reason inactivity).
  static String endedBody(int moves, String? name, {bool lapsed = false}) =>
      '${lapsed ? 'Nobody moved for 14 days, so this' : 'This'} game ended '
      'after $moves ${moves == 1 ? 'move' : 'moves'}, with no\u00A0winner.';

  // How to play
  static const List<String> howToPlay = [
    'You and your partner take turns to move one piece. White moves first.',
    'Touch one of your pieces to see every square it can go to.',
    'You win by checkmate: your partner\'s king is attacked and cannot get '
        'away.',
    'There is no clock. Move whenever you have a minute, and your partner '
        'is told it is their move.',
    'Tap the round button with the cap beside your name to see how each '
        'piece moves.',
  ];

  // The chat card
  static const String cardDraw = 'Draw';

  // Past games
  static const String pastGamesEmpty = 'No finished games yet.';
  static const String pastGamesFailed = 'Past games could not be loaded.';

  /// How a finished game ended, for the viewer. [youWon] null: a draw,
  /// which [reason] says (null or unknown: "A draw"). [resigned]: the loser
  /// resigned; otherwise it was checkmate.
  static String pastGameLine({
    required bool? youWon,
    required bool resigned,
    String? name,
    ChessEndReason? reason,
  }) {
    if (youWon == null) {
      return switch (reason) {
        ChessEndReason.stalemate => 'A draw by stalemate',
        ChessEndReason.agreement => 'A draw you agreed',
        ChessEndReason.repetition =>
          'A draw when a position came up three times',
        ChessEndReason.seventyFiveMoves =>
          'A draw after 75 moves each with no capture or pawn move',
        ChessEndReason.insufficientMaterial =>
          'A draw with too few pieces left to win',
        _ => 'A draw',
      };
    }
    if (resigned) {
      return youWon ? '${_startName(name)} resigned' : 'You resigned';
    }

    return youWon
        ? 'You won by checkmate'
        : '${_startName(name)} won by checkmate';
  }

  /// A Past games row, for a screen reader; [date] is what the row shows,
  /// [line] its [pastGameLine].
  static String pastGameLabel(String date, String line) =>
      'Game of $date. $line';

  // The board in play
  static const String youInCheck = 'You are in check.';
  static String theyInCheck(String? name) => '${_startName(name)} is in check.';

  /// The status sentence: whose move, with the check put first when the
  /// side to move is in check.
  static String status({
    required bool mine,
    required bool inCheck,
    String? name,
  }) {
    final turn = mine ? yourMove : theirMove(name);
    if (!inCheck) return turn;
    return '${mine ? youInCheck : theyInCheck(name)} $turn';
  }

  /// A player's row's bold name: "You", or the partner's.
  static const String you = 'You';
  static String partnerRowName(String? name) => _startName(name);

  static String _taken(List<ChessKind> taken) {
    final names = [for (final kind in taken) 'a ${kindName(kind)}'];
    if (names.length == 1) return names.single;
    return '${names.sublist(0, names.length - 1).join(', ')} and '
        '${names.last}';
  }

  /// A player's row, for a screen reader: who, which colour, and what
  /// they have taken.
  static String playerRow({
    required bool mine,
    required ChessSide side,
    required List<ChessKind> taken,
    String? name,
  }) {
    final who = mine ? 'You play' : '${_startName(name)} plays';
    final has = mine ? 'have' : 'has';
    final what = taken.isEmpty ? 'nothing yet' : _taken(taken);
    return '$who ${sideName(side)} and $has taken $what.';
  }

  /// Under the tick once a move has gone through.
  static const String moveSent = 'Sent';
  static const String moveNotSent =
      'Your move did not send. Check your connection and try again.';
  static const String moveNotAccepted =
      'That move was not accepted, so nothing has changed.';

  // Promotion
  static const String promotionTitle =
      'Your pawn has reached the last row. Choose the piece it becomes.';
  // "a queen" held together: the label never leaves the piece's name
  // alone on its second line (Task 21).
  static String promoteTo(ChessKind kind) =>
      'Promote to a\u00A0${kindName(kind)}';

  // A draw offer
  static const String offerDraw = 'Offer a draw';

  /// The question before an offer is sent: its title, and what it means.
  static String offerDrawTitle(String? name) =>
      'Offer ${GameStrings.partnerLabel(name)} a draw?';
  static const String offerDrawBody =
      'If they accept, the game ends with no winner.';

  /// In place of Offer a draw while my offer is open.
  static String drawOffered(String? name) =>
      'You offered a draw. ${_startName(name)} can accept it or keep '
      'playing.';

  /// In place of my offer's sentence once the partner has kept playing
  /// (Keep playing, or a move), while that position stands (review M1).
  static String drawDeclined(String? name) =>
      '${_startName(name)} kept playing, so the game goes on.';

  /// The partner's open offer, under the status sentence and the line.
  static String drawOfferFrom(String? name) =>
      '${_startName(name)} offers a draw.';
  static const String acceptDraw = 'Accept the draw';
  static const String declineDraw = 'Keep playing';
  static const String drawTooSoon =
      'You can offer a draw again after you have each made another move.';
  static const String drawNotSent =
      'That did not send. Check your connection and try again.';

  /// An offer confirmed after the partner had moved: the server took no
  /// offer for the old position (review M4).
  static const String drawOfferStale =
      'The board changed, so your draw offer was not sent.';

  // The result

  /// The word spelled in tiles on the result.
  static String resultWord(ChessEndReason reason) => switch (reason) {
    ChessEndReason.checkmate => 'CHECKMATE',
    ChessEndReason.resignation => 'RESIGNED',
    ChessEndReason.stalemate => 'STALEMATE',
    ChessEndReason.agreement ||
    ChessEndReason.repetition ||
    ChessEndReason.seventyFiveMoves ||
    ChessEndReason.insufficientMaterial => 'DRAW',
  };

  /// The result's headline, for the viewer. [viewerWon] is null for a draw
  /// (and, defensively, for a win by neither partner); [viewerToMove] says
  /// whose stalemate it is.
  static String resultHeadline({
    required ChessEndReason reason,
    required bool? viewerWon,
    required bool viewerToMove,
    String? name,
  }) {
    final mid = GameStrings.partnerLabel(name);
    switch (reason) {
      case ChessEndReason.checkmate:
        if (viewerWon == null) return 'Checkmate.';
        return viewerWon
            ? 'Checkmate. You won.'
            : 'Checkmate. ${_startName(name)} won.';
      case ChessEndReason.resignation:
        if (viewerWon == null) return resultOver;
        return viewerWon
            ? '${_startName(name)} resigned, so you won.'
            : 'You resigned, so $mid won.';
      case ChessEndReason.stalemate:
        return viewerToMove
            ? 'It is a draw by stalemate: you have no move you are allowed '
                'to make, and you are not in check.'
            : 'It is a draw by stalemate: $mid has no move they are allowed '
                'to make, and is not in check.';
      case ChessEndReason.agreement:
        return 'You agreed a draw.';
      case ChessEndReason.repetition:
        return 'It is a draw, because the same position came up three times.';
      case ChessEndReason.seventyFiveMoves:
        return 'It is a draw, because 75 moves each went by with no capture '
            'and no pawn move.';
      case ChessEndReason.insufficientMaterial:
        return 'It is a draw, because neither of you has enough pieces left '
            'to give checkmate.';
    }
  }

  /// [text] with its last two words held on one line by a no-break space:
  /// a large headline never leaves one word alone on its last line
  /// ("Checkmate. You / won."). For the eye only; a screen reader reads
  /// the space as any other.
  static String lastWordsTogether(String text) {
    final at = text.lastIndexOf(' ');
    if (at <= 0) return text;
    return '${text.substring(0, at)}\u00A0${text.substring(at + 1)}';
  }

  /// A completed game whose reason this app does not know (a newer
  /// server): its headline and tile word.
  static const String resultOver = 'This game of chess is over.';
  static const String resultOverWord = 'OVER';

  /// Under the final position; [moves] is full moves, (ply + 1) ~/ 2.
  static String movesPlayed(int moves) =>
      'The game took $moves ${moves == 1 ? 'move' : 'moves'}.';

  // Leaving a game in play (Decision 7): End game before two half-moves,
  // Resign after.
  static const String endGame = 'End game';

  /// End game's question: its title, and what it means.
  static const String endGameTitle = 'End this game?';
  static const String endGameBody =
      'You have not both made a move yet, so this game will end with no '
      'result.';
  static const String resign = 'Resign';

  /// Resign's question: its title, and what it means.
  static const String resignTitle = 'Resign this game?';
  static String resignBody(String? name) =>
      'If you resign, ${GameStrings.partnerLabel(name)} wins the game.';
  static const String keepPlaying = 'Keep playing';
  static const String leaveFailed =
      'That did not send. Check your connection and try again.';

  // The invitation
  static const String inviteYouAreWhite = 'You play White and move first';
  static String inviteYouAreBlack(String? name) =>
      '${_startName(name)} plays White and moves first';
  static const String inviteNoClock = 'No clock';
  static const String inviteShowsMoves = 'Shows where each piece can go';
  static String inviteSentHeading(String? name) =>
      'Waiting for ${GameStrings.partnerLabel(name)} to join';
  static String inviteHeading(String? name) =>
      '${_startName(name)} wants to play chess with you';
  static const String inviteNote =
      'New to chess? Touch any piece and the board shows where it can go.';
  static const String inviteWaitingForYou = 'Waiting for you';
  static const String join = 'Join';
  static const String notNow = 'Not now';
  static const String cancelInvitation = 'Cancel invitation';
  static const String joinFailed = 'You could not join. Try\u00A0again.';

  // Teaching (Task 17): the line under the status sentence says why a
  // touch did nothing.

  /// How [kind] moves: one sentence, the pieces sheet's too.
  static String shape(ChessKind kind) => switch (kind) {
    ChessKind.pawn =>
      'A pawn moves one square straight ahead, or two on its first move, '
          'and it captures one square diagonally.',
    ChessKind.knight =>
      'A knight moves in an L: two squares one way, then one square to the '
          'side.',
    ChessKind.bishop =>
      'A bishop moves diagonally, as far as the way is clear.',
    ChessKind.rook =>
      'A rook moves in a straight line, along a row or a column, as far as '
          'the way is clear.',
    ChessKind.queen =>
      'A queen moves in a straight line or diagonally, as far as the way is '
          'clear.',
    ChessKind.king => 'A king moves one square in any direction.',
  };

  /// Why the picked-up [piece] cannot go where it was touched to.
  static String refusal(ChessRefusal reason, ChessKind piece) =>
      switch (reason) {
        ChessRefusal.shape => shape(piece),
        ChessRefusal.blocked =>
          'Another piece is in the way, and only a knight can jump over '
              'pieces.',
        ChessRefusal.pawnStraightCapture =>
          'A pawn cannot move straight onto another piece. It captures one '
              'square diagonally.',
        ChessRefusal.pawnDiagonalNeedsCapture =>
          'A pawn moves diagonally only when it captures a piece there.',
        ChessRefusal.pawnDoubleStep =>
          'A pawn can move two squares only on its first move.',
        ChessRefusal.leavesKingInCheck =>
          'That would leave your king in check.',
        ChessRefusal.kingIntoCheck =>
          'Your king cannot move onto a square that is attacked.',
        ChessRefusal.mustAnswerCheck =>
          'You are in check, so your move has to get your king out of it.',
        ChessRefusal.castleNoRight =>
          'You cannot castle on that side any more, because your king has '
              'moved, or that rook has moved or been taken.',
        ChessRefusal.castleOutOfCheck =>
          'You cannot castle while your king is in check.',
        ChessRefusal.castleBlocked =>
          'You can castle only when the squares between your king and your '
              'rook are empty.',
        ChessRefusal.castleThroughCheck =>
          'Your king cannot castle through or onto a square that is '
              'attacked.',
      };

  /// One of my pieces, touched, that has no move.
  static String nowhereToGo(ChessKind piece, {required bool inCheck}) =>
      inCheck
          ? 'This ${kindName(piece)} cannot get your king out of check.'
          : 'This ${kindName(piece)} has nowhere to go right now.';

  /// One of the partner's pieces, touched with nothing picked up.
  static String partnersPiece(String? name) =>
      "That piece is ${GameStrings.partnerLabel(name)}'s.";

  // The setting (Decision 13).
  static const String showMoves = 'Show where pieces can go';
  static const String showMovesBody =
      'When you touch one of your pieces, the board marks every square it '
      'can move to.';

  // How the pieces move.
  static const String piecesTitle = 'How the pieces move';

  /// A piece's name on the sheet: "Pawn".
  static String pieceTitle(ChessKind kind) {
    final name = kindName(kind);
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  /// The sheet's entries after the six pieces.
  static const List<({String title, String body})> piecesEntries = [
    (
      title: 'Check',
      body: 'Your king is attacked. Your next move has to end the attack.',
    ),
    (
      title: 'Checkmate',
      body: 'The king is attacked and no move can save it. The game is over.',
    ),
    (
      title: 'Castling',
      body:
          'Once in a game your king can move two squares towards a rook, and '
          'the rook jumps over it. Neither may have moved, the squares '
          'between must be empty, and the king may not be in check or cross '
          'an attacked square.',
    ),
    (
      title: 'Taking in passing',
      body:
          'When a pawn moves two squares and lands beside your pawn, you may '
          'take it on your very next move as if it had moved one. The board '
          'rings the empty square your pawn moves to, and the pawn beside it '
          'is taken.',
    ),
    (
      title: 'Promotion',
      body:
          'A pawn that reaches the last row becomes a queen, a rook, a '
          'bishop or a knight. You choose.',
    ),
    (
      title: 'Draws',
      body:
          'The game is a draw when the player to move has no move and is not '
          'in check, when the same position comes up three times, when 75 '
          'moves each pass with no capture and no pawn move, when neither '
          'side can give checkmate, or when you both agree.',
    ),
  ];

  // The first-game tutorial.
  static String coachSide(ChessSide side, String? name) =>
      side == ChessSide.white
          ? 'This is the board from your side. You play White, so you move '
              'first.'
          : 'This is the board from your side. You play Black, so '
              '${GameStrings.partnerLabel(name)} moves first.';
  static const String coachTouch =
      'Touch one of your pieces to see where it can go. A dot is a free '
      'square, and a ring is a piece you can take.';
  static const String coachWhy =
      'Touch a marked square to move there. If a move is not allowed, the '
      'game tells you why.';
  static const String coachHelp =
      'This button shows how each piece moves, whenever you want it.';

  // The partner's last move, replayed, and the move list (Task 18).

  /// "the king's side" / "the queen's side", for a castling [move].
  static String _castleSide(ChessMove move) =>
      move.isCastleKingSide ? "the king's side" : "the queen's side";

  /// [move] played from [before], said in one sentence (two with
  /// [givesCheck]): [mine] says "You"/"Your", else the partner's [name] or
  /// "Your partner".
  static String moveSentence(
    ChessPosition before,
    ChessMove move, {
    required bool mine,
    String? name,
    required bool givesCheck,
  }) {
    final who = mine ? 'You' : _startName(name);
    final whose = mine ? 'Your' : "${_startName(name)}'s";
    final theirs = mine ? "${GameStrings.partnerLabel(name)}'s" : 'your';
    final to = chessSquareName(move.to);
    final kind = kindName(move.piece);
    final String said;
    if (move.isCastle) {
      said = '$who castled on ${_castleSide(move)}.';
    } else if (move.promotion != null && move.captured != null) {
      // A promotion that captures: both, in one sentence.
      said =
          '$whose pawn took $theirs ${kindName(move.captured!)} on $to and '
          'became a ${kindName(move.promotion!)}.';
    } else if (move.promotion != null) {
      said =
          '$whose pawn reached the last row and became a '
          '${kindName(move.promotion!)}.';
    } else if (move.isEnPassant) {
      said = '$whose pawn took $theirs pawn in passing.';
    } else if (move.captured != null) {
      said = '$whose $kind took $theirs ${kindName(move.captured!)} on $to.';
    } else {
      said = '$who moved a $kind to $to.';
    }
    if (!givesCheck) return said;
    return '$said ${mine ? theyInCheck(name) : youInCheck}';
  }

  /// [move] played from [before] in a few words, for the move list's
  /// screen-reader label: "knight to f3", "pawn takes pawn on d5",
  /// "castles on the king's side". The parts [moveSentence] says.
  static String moveWords(
    ChessPosition before,
    ChessMove move, {
    required bool givesCheck,
  }) {
    final to = chessSquareName(move.to);
    final kind = kindName(move.piece);
    final String words;
    if (move.isCastle) {
      words = 'castles on ${_castleSide(move)}';
    } else if (move.isEnPassant) {
      words = 'pawn takes pawn in passing';
    } else {
      final taken = move.captured;
      final where =
          taken == null
              ? '$kind to $to'
              : '$kind takes ${kindName(taken)} on $to';
      final promotion = move.promotion;
      words =
          promotion == null
              ? where
              : '$where and becomes a ${kindName(promotion)}';
    }
    return givesCheck ? '$words, check' : words;
  }

  static const String seeMoves = 'See the moves';

  /// Under the move list's header: what the letters mean (final review
  /// M6). The rows read in words to a screen reader, so this is visual.
  static const String movesKey =
      'Each move names the piece and the square it went to. K is the king, '
      'Q the queen, R a rook, B a bishop and N a knight, and a pawn has no '
      'letter. An x means it took a piece, + means check, # means '
      'checkmate, =Q means a pawn became a queen, and O-O means castling.';
  static const String movesTitle = 'The moves so far';
  static const String noMovesYet = 'Nobody has moved yet.';

  /// The move list's header: who plays White.
  static String whiteIs({required bool mine, String? name}) =>
      mine ? 'You play White.' : '${_startName(name)} plays White.';

  /// One row of the move list, for a screen reader: [white] and [black]
  /// are [moveWords]; [black] null while Black has not answered. [newest]:
  /// the game's newest move is in this row, and it is said.
  static String moveRow(
    int number,
    String white,
    String? black, {
    bool newest = false,
  }) =>
      'Move $number. White: $white.${black == null ? '' : ' Black: $black.'}'
      '${newest ? ' $newestMove' : ''}';

  /// Said after the row that holds the game's newest move.
  static const String newestMove = 'This is the newest move.';
}
