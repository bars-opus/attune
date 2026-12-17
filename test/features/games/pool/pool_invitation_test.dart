import 'dart:io';

import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_game_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_invitation_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Pool's invitation through the real router, as chess_invitation_test:
/// who breaks, no clock, Join, Not now and Cancel invitation.
void main() {
  late FakePoolReferee referee;
  late ControlledLive live;

  setUp(() => live = ControlledLive());
  tearDown(() => live.close());

  /// Ama's invitation: I accept, so I break.
  PoolFakeGame theirs() => PoolFakeGame(sessionId: 's1', status: 'invited');

  /// My invitation: Ama accepts, so Ama breaks.
  PoolFakeGame mine() => PoolFakeGame(
    sessionId: 's1',
    status: 'invited',
    initiatorId: poolMe,
    breakerId: poolPartner,
  );

  Future<void> open(WidgetTester tester, PoolFakeGame game) async {
    referee = FakePoolReferee(game: game);
    await pumpPoolRouter(tester, referee: referee, live: live);
  }

  testWidgets('their invitation says who started it, that I break and that '
      'there is no clock, on the shared invite screen', (tester) async {
    await open(tester, theirs());
    expect(find.byType(GameInviteScreen), findsOneWidget);
    expect(find.text(PoolStrings.inviteHeading(en, 'Ama')), findsOneWidget);
    expect(find.text(PoolStrings.inviteYouBreak(en)), findsOneWidget);
    expect(find.text(PoolStrings.inviteNoClock(en)), findsOneWidget);
    expect(find.text(PoolStrings.join(en)), findsOneWidget);
    expect(find.text(PoolStrings.notNow(en)), findsOneWidget);
  });

  testWidgets('my invitation says Ama breaks and offers Cancel invitation', (
    tester,
  ) async {
    await open(tester, mine());
    expect(find.text(PoolStrings.inviteSentHeading(en, 'Ama')), findsOneWidget);
    expect(find.text(PoolStrings.inviteTheyBreak(en, 'Ama')), findsOneWidget);
    expect(find.text(PoolStrings.inviteNoClock(en)), findsOneWidget);
    expect(find.text(PoolStrings.cancelInvitation(en)), findsOneWidget);
    expect(find.text(PoolStrings.join(en)), findsNothing);
  });

  testWidgets('Join accepts, and the table is next with my break', (
    tester,
  ) async {
    await open(tester, theirs());
    await tester.tap(find.text(PoolStrings.join(en)));
    await tester.pumpAndSettle();
    expect(referee.count('acceptSession'), 1);
    expect(find.byType(PoolPlayScreen), findsOneWidget);
    expect(find.text(PoolStrings.yourShot(en)), findsOneWidget);
  });

  testWidgets('Join that fails says so in place and reads nothing again', (
    tester,
  ) async {
    await open(tester, theirs());
    final before = referee.count('getState');
    referee.failNext(const SocketException('offline'));
    await tester.tap(find.text(PoolStrings.join(en)));
    await tester.pumpAndSettle();
    expect(find.text(PoolStrings.joinFailed(en)), findsOneWidget);
    expect(referee.count('getState'), before);
    expect(find.byType(PoolInvitationScreen), findsOneWidget);
  });

  testWidgets('two taps on Join join once', (tester) async {
    await open(tester, theirs());
    await tester.tap(find.text(PoolStrings.join(en)));
    await tester.tap(find.text(PoolStrings.join(en)), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(referee.count('acceptSession'), 1);
  });

  testWidgets('Not now ends it while it waits, and leaves by the game\'s '
      'route', (tester) async {
    await open(tester, theirs());
    await tester.tap(find.text(PoolStrings.notNow(en)));
    await tester.pumpAndSettle();
    expect(referee.count('endSession'), 1);
    expect(referee.game.status, 'abandoned');
    expect(find.byType(PoolGameScreen), findsNothing);
  });

  testWidgets('Cancel invitation after Ama joined ends nothing: the table '
      'is shown', (tester) async {
    await open(tester, mine());
    referee.partnerAccepts();
    await tester.tap(find.text(PoolStrings.cancelInvitation(en)));
    await tester.pumpAndSettle();
    expect(referee.game.status, 'active');
    expect(find.byType(PoolPlayScreen), findsOneWidget);
  });
}
