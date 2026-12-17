import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:attune/features/chat/presentation/widgets/chat_plan_card.dart';
import 'package:attune/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Message _file({MessageStatus status = MessageStatus.sent}) => Message(
  id: 'm1',
  clientMessageId: 'c1',
  relationshipId: 'r1',
  senderId: 'me',
  content: '',
  createdAt: DateTime(2026, 12, 11, 10),
  status: status,
  isMine: true,
  mediaType: 'file',
  mediaKey: 'chat-media/abc.pdf',
  fileName: 'Lease agreement.pdf',
  fileSizeBytes: 1258291,
);

Future<void> _pump(WidgetTester tester, Message message) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatRepositoryProvider.overrideWithValue(
          FakeChatRepository(currentUserId: 'me'),
        ),
      ],
      child: withScreenUtil(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MessageBubble(
              message: message,
              onTimestampRevealChanged: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'a file bubble shows its name, type and size (owner 2026-12-11)',
    (tester) async {
      await _pump(tester, _file());

      expect(find.text('Lease agreement.pdf'), findsOneWidget);
      expect(find.text('PDF · 1.2 MB'), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-file-c1')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Unsupported message'), findsNothing);
    },
  );

  testWidgets('a file still sending shows its ring', (tester) async {
    await _pump(tester, _file(status: MessageStatus.sending));

    expect(find.text('Lease agreement.pdf'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  group('shared plan card (owner 2026-12-11)', () {
    Message plan({String? entryId = 'e1', String caption = ''}) => Message(
      id: 'm2',
      clientMessageId: 'c2',
      relationshipId: 'r1',
      senderId: 'me',
      content: caption,
      createdAt: DateTime(2026, 12, 11, 10),
      status: MessageStatus.sent,
      isMine: true,
      mediaType: 'plan',
      planningEntryId: entryId,
      planCard: const {
        'title': 'Trip to Accra',
        'category_name': 'Trips',
        'category_icon': 'plane',
        'category_color': 'blue',
      },
    );

    testWidgets('a caption shows once, under the card (20270110101200)', (
      tester,
    ) async {
      await _pump(tester, plan(caption: 'Shall we book this?'));

      expect(find.text('Trip to Accra'), findsOneWidget);
      expect(find.text('Shall we book this?'), findsOneWidget);
      final card = tester.getRect(find.byKey(const ValueKey('chat-plan-c2')));
      final caption = tester.getRect(find.text('Shall we book this?'));
      expect(caption.top, greaterThanOrEqualTo(card.bottom));
    });

    // Owner 2026-12-11: the card fills the width it is given, so the
    // chevron sits on the right edge however long the title is.
    testWidgets('the chevron is on the right edge, short title or long', (
      tester,
    ) async {
      Future<double> chevronRight(String title) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(
              child: SizedBox(
                width: 380,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ChatPlanCard(
                    key: const ValueKey('card'),
                    message: plan().copyWith(
                      planCard: {...plan().planCard!, 'title': title},
                    ),
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.getSize(find.byKey(const ValueKey('card'))).width, 380);
        return tester.getTopRight(find.byIcon(Icons.chevron_right_rounded)).dx;
      }

      final short = await chevronRight('Dubai');
      final cardRight =
          tester.getTopRight(find.byKey(const ValueKey('card'))).dx;
      final long = await chevronRight('Bead making with the whole family');
      expect(short, long);
      // At the card's own right edge (inside its 8 px of chevron margin).
      expect(cardRight - short, lessThanOrEqualTo(8));
    });

    // Owner 2026-12-11: about to be sent, the chevron is a close.
    testWidgets('with onClose: a close in place of the chevron', (
      tester,
    ) async {
      var closed = 0;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ChatPlanCard(
              message: plan(),
              color: Colors.black,
              onClose: () => closed++,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(find.byKey(const ValueKey('chat-plan-c2')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('chat-plan-close')));
      expect(closed, 1);
    });

    testWidgets('shows the title once and its category, and opens', (
      tester,
    ) async {
      await _pump(tester, plan());

      expect(find.text('Trip to Accra'), findsOneWidget);
      expect(find.text('Plan in Trips'), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-plan-c2')), findsOneWidget);
    });

    testWidgets('a plan removed for good says so and opens nothing', (
      tester,
    ) async {
      await _pump(tester, plan(entryId: null));

      expect(find.text('This plan was removed'), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-plan-c2')), findsNothing);
    });
  });

  group('shared contact card (Contacts phase 1)', () {
    Message contact(ContactCard? card) => Message(
      id: 'm3',
      clientMessageId: 'c3',
      relationshipId: 'r1',
      senderId: 'me',
      content: 'Kofi Mensah',
      createdAt: DateTime(2026, 12, 11, 10),
      status: MessageStatus.sent,
      isMine: true,
      mediaType: 'contact',
      contactCard: card,
    );

    testWidgets('shows initials, the name once, the role and first number, '
        'and opens the actions', (tester) async {
      await _pump(
        tester,
        contact(
          const ContactCard(
            name: 'Kofi Mensah',
            role: 'Caterer',
            phones: ['+233 24 123 4567', '+233 20 000 0000'],
          ),
        ),
      );

      expect(find.text('KM'), findsOneWidget);
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('Caterer'), findsOneWidget);
      expect(find.text('+233 24 123 4567'), findsOneWidget);
      expect(find.text('+233 20 000 0000'), findsNothing);
      expect(find.text('Unsupported message'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('chat-contact-c3')));
      await tester.pumpAndSettle();
      expect(find.text('Save to my contacts'), findsOneWidget);
      expect(find.byKey(const ValueKey('contact-call-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('contact-call-1')), findsOneWidget);
    });

    testWidgets('a card with no number shows the email and offers no call', (
      tester,
    ) async {
      await _pump(
        tester,
        contact(
          const ContactCard(name: 'Ama', emails: ['ama@example.com']),
        ),
      );

      expect(find.text('ama@example.com'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('chat-contact-c3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('contact-call-0')), findsNothing);
      expect(find.byKey(const ValueKey('contact-whatsapp-0')), findsNothing);
      expect(
        find.byKey(const ValueKey('contact-send-email-0')),
        findsOneWidget,
      );
    });

    testWidgets('a card the server no longer has says so and opens nothing', (
      tester,
    ) async {
      await _pump(tester, contact(null));

      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('This contact is no longer available'), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-contact-c3')), findsNothing);
    });
  });
}
