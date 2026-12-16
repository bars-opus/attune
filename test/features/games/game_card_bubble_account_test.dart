import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'platform/support/auth_switch.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

const _invitation = GameCardState(
  gameType: 'truth_or_dare',
  status: 'invited',
  currentTurnUserId: null,
  winnerUserId: null,
  currentRound: null,
  totalRounds: null,
);

void main() {
  testWidgets("the chat card names the second account's partner after a "
      'switch, never the first account\'s', (tester) async {
    // 'a' (partner Bea) signs out and 'b' (partner Cal) signs in on the
    // same phone and opens the chat. The name watches the account, as the
    // real one does (pinned in platform/game_account_test.dart).
    final auth = AuthSwitch('a');
    addTearDown(auth.close);
    final chatShown = ValueNotifier(true);
    final calsName = Completer<String?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...auth.overrides,
          gameCardProvider.overrideWith((ref, id) => Stream.value(_invitation)),
          gamePartnerNameProvider.overrideWith((ref) async {
            final account = ref.watch(currentUserIdProvider);
            if (account == 'b') return calsName.future;
            return account == 'a' ? 'Bea' : null;
          }),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.lightTheme,
                home: Scaffold(
                  body: ValueListenableBuilder<bool>(
                    valueListenable: chatShown,
                    builder:
                        (context, shown, _) =>
                            shown
                                ? GameMessageBubble(
                                  sessionId: 's1',
                                  viewerId: auth.signedIn ?? '',
                                  viewerIsSender: true,
                                  onTap: (_, __, ___) {},
                                )
                                : const Text('signed out'),
                  ),
                ),
              ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    // The control: the first account's invitation names its partner.
    expect(find.text('Waiting for Bea'), findsOneWidget);

    chatShown.value = false;
    await tester.pump();
    expect(find.text('signed out'), findsOneWidget);
    auth.signOut();
    await tester.pump();
    auth.signIn('b');
    chatShown.value = true;
    await tester.pump();
    await tester.pump();

    // B's name is being read: the neutral words, never Bea.
    expect(find.text('Waiting for your partner'), findsOneWidget);
    expect(find.textContaining('Bea'), findsNothing);

    calsName.complete('Cal');
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Waiting for Cal'), findsOneWidget);
    expect(find.textContaining('Bea'), findsNothing);
  });
}
