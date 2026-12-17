import 'dart:io';

import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/widgets/chat_plan_card.dart';
import 'package:attune/features/chat/presentation/widgets/reply_media_thumb.dart';
import 'package:attune/features/chat/presentation/widgets/reply_composer_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  Widget harness(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Align(alignment: Alignment.bottomCenter, child: child),
      ),
    );
  }

  // Owner 2026-12-11: replying to a shared plan shows its category icon
  // on its colour, not the plain plan icon.
  testWidgets('a plan reply shows its category icon', (tester) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Dubai',
          kind: ReplyPreviewKind.plan,
          planCard: const {
            'title': 'Dubai',
            'category_icon': 'plane',
            'category_color': 'blue',
          },
          onClose: () {},
        ),
      ),
    );

    expect(find.byType(ReplyPlanIcon), findsOneWidget);
    expect(find.byIcon(Icons.event_note_outlined), findsNothing);
  });

  testWidgets('a plan reply with no card keeps the plain plan icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Dubai',
          kind: ReplyPreviewKind.plan,
          onClose: () {},
        ),
      ),
    );

    expect(find.byType(ReplyPlanIcon), findsNothing);
    expect(find.byIcon(Icons.event_note_outlined), findsOneWidget);
  });

  testWidgets('renders as an immediately settled flight destination', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'A message worth answering',
          onClose: () {},
        ),
      ),
    );

    expect(
      find.textContaining('Replying to you', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('A message worth answering', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reply-preview-surface-motion')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reply-preview-content-opacity')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reply-preview-accent-rail')),
      findsNothing,
    );
  });

  testWidgets('surface key measures the card inside its outer padding', (
    tester,
  ) async {
    final surfaceKey = GlobalKey();

    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          surfaceKey: surfaceKey,
          quotedText: 'Measured destination',
          onClose: () {},
        ),
      ),
    );

    final previewRect = tester.getRect(find.byType(ReplyComposerPreview));
    final surfaceRect = tester.getRect(find.byKey(surfaceKey));
    expect(surfaceRect.left, greaterThan(previewRect.left));
    expect(surfaceRect.right, lessThan(previewRect.right));
    expect(surfaceRect.bottom, previewRect.bottom);
  });

  testWidgets('close delegates cancellation to the screen flight owner', (
    tester,
  ) async {
    var closeCount = 0;
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Fly me back',
          onClose: () => closeCount++,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Cancel reply'));
    expect(closeCount, 1);
  });

  testWidgets('uses the sender bubble surface when replying to your message', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Outgoing bubble',
          isMine: true,
          onClose: () {},
        ),
      ),
    );

    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, ThemeData.light().chatColors.senderBubble);
  });

  testWidgets('keeps the neutral surface when replying to their message', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(quotedText: 'Incoming bubble', onClose: () {}),
      ),
    );

    final context = tester.element(find.byType(ReplyComposerPreview));
    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, Theme.of(context).colorScheme.surface);
  });

  testWidgets('can label partner replies by name', (tester) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Incoming bubble',
          replyingToLabel: 'James',
          onClose: () {},
        ),
      ),
    );

    expect(
      find.textContaining('Replying to James', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('shows a game icon beside a game reply preview', (tester) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Snakes and Ladders',
          kind: ReplyPreviewKind.game,
          onClose: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.sports_esports_outlined), findsOneWidget);
    expect(
      find.textContaining('Snakes and Ladders', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('shows media type icons beside media reply previews', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            ReplyComposerPreview(
              quotedText: 'Photo',
              kind: ReplyPreviewKind.image,
              onClose: () {},
            ),
            ReplyComposerPreview(
              quotedText: 'Video',
              kind: ReplyPreviewKind.video,
              onClose: () {},
            ),
            ReplyComposerPreview(
              quotedText: 'Voice message',
              kind: ReplyPreviewKind.audio,
              onClose: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.byIcon(Icons.videocam_outlined), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_rounded), findsNothing);
  });

  testWidgets('replying to a photo shows the photo, not the photo icon '
      '(owner 2026-12-11)', (tester) async {
    // A 1×1 PNG on disk: the photo while it's still on its way out.
    final dir = Directory.systemTemp.createTempSync('reply_photo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/p.png')..writeAsBytesSync(_png);
    final photo = Message(
      id: 'p1',
      clientMessageId: 'cp1',
      relationshipId: 'r1',
      senderId: 'me',
      content: '',
      createdAt: DateTime(2026, 12, 11),
      status: MessageStatus.sent,
      isMine: true,
      mediaType: 'image',
      localMediaPath: file.path,
    );
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Photo',
          kind: ReplyPreviewKind.image,
          photo: photo,
          onClose: () {},
        ),
      ),
    );
    expect(find.byType(ReplyMediaThumb), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReplyMediaThumb),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.image_outlined), findsNothing);
  });

  testWidgets('replying to a video shows its poster with a play mark', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('reply_poster');
    addTearDown(() => dir.deleteSync(recursive: true));
    final poster = File('${dir.path}/poster.png')..writeAsBytesSync(_png);
    final video = Message(
      id: 'v1',
      clientMessageId: 'cv1',
      relationshipId: 'r1',
      senderId: 'me',
      content: '',
      createdAt: DateTime(2026, 12, 11),
      status: MessageStatus.sent,
      isMine: true,
      mediaType: 'video',
      localThumbnailPath: poster.path,
    );
    expect(ReplyMediaThumb.canShow(video), isTrue);
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Video',
          kind: ReplyPreviewKind.video,
          photo: video,
          onClose: () {},
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ReplyMediaThumb),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ReplyMediaThumb),
        matching: find.byIcon(Icons.play_arrow_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.videocam_outlined), findsNothing);
  });

  test('a view-once video or a streak is never previewed', () {
    Message m({required String type, bool viewOnce = false}) => Message(
      id: 'x',
      clientMessageId: 'cx',
      relationshipId: 'r1',
      senderId: 'me',
      content: '',
      createdAt: DateTime(2026, 12, 11),
      status: MessageStatus.sent,
      isMine: true,
      mediaType: type,
      isViewOnce: viewOnce,
    );
    expect(ReplyMediaThumb.canShow(m(type: 'video', viewOnce: true)), isFalse);
    expect(ReplyMediaThumb.canShow(m(type: 'streak')), isFalse);
    expect(ReplyMediaThumb.canShow(m(type: 'audio')), isFalse);
    expect(ReplyMediaThumb.canShow(m(type: 'image')), isTrue);
  });

  testWidgets('shows the opened streak affordance in reply previews', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Opened',
          kind: ReplyPreviewKind.streakOpened,
          onClose: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.check_box_outline_blank_rounded), findsOneWidget);
    expect(find.textContaining('Opened', findRichText: true), findsOneWidget);
  });

  testWidgets('media reply icons use adaptive background ink', (tester) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Video',
          kind: ReplyPreviewKind.video,
          onClose: () {},
        ),
      ),
    );

    final context = tester.element(find.byType(ReplyComposerPreview));
    final icon = tester.widget<Icon>(find.byIcon(Icons.videocam_outlined));
    final container = tester.widget<Container>(
      find
          .ancestor(
            of: find.byIcon(Icons.videocam_outlined),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration as BoxDecoration;

    expect(decoration.color, Theme.of(context).colorScheme.onBackground);
    expect(icon.color, Theme.of(context).colorScheme.background);
  });

  testWidgets('audio reply icon uses the voice accent instead of media ink', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        ReplyComposerPreview(
          quotedText: 'Voice message',
          kind: ReplyPreviewKind.audio,
          onClose: () {},
        ),
      ),
    );

    final context = tester.element(find.byType(ReplyComposerPreview));
    final container = tester.widget<Container>(
      find
          .ancestor(
            of: find.byIcon(Icons.play_arrow_rounded),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration as BoxDecoration;

    expect(decoration.color, Theme.of(context).chatColors.voiceAccent);
  });
}

/// A 1×1 PNG.
const _png = <int>[
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
      0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
      0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0,
      0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00,
      0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
    ];
