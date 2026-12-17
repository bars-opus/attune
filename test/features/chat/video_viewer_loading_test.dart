// Owner 2026-12-12: opening a video shows its poster (or its blur) at once,
// not a bare spinner on black, and the player's poster comes from this
// phone when it is here rather than from a fresh download.
import 'dart:async';
import 'dart:io';

import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/services/chat_poster_prewarmer.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/presentation/screens/video_viewer_screen.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Message _video({String? localThumbnailPath, String? signedThumbnailUrl}) =>
    Message(
      id: 'v1',
      clientMessageId: 'client-v1',
      relationshipId: 'relationship',
      senderId: 'partner',
      content: '',
      createdAt: DateTime(2026, 12, 12, 12),
      status: MessageStatus.sent,
      isMine: false,
      mediaKey: 'chat-media/rel/v1.mp4',
      mediaType: 'video',
      mediaThumbnailKey: 'chat-media/rel/v1.jpg',
      localThumbnailPath: localThumbnailPath,
      signedThumbnailUrl: signedThumbnailUrl,
      mediaWidth: 1080,
      mediaHeight: 1920,
      mediaBlurhash: 'LEHV6nWB2yk8pyo0adR*.7kCMdnj',
    );

void main() {
  setUp(ChatPosterPrewarmer.debugClearReadyPosterPaths);

  testWidgets('a video still on its way opens on its poster, no spinner', (
    tester,
  ) async {
    final repo = FakeChatRepository(currentUserId: 'me')
      ..signMediaUrlGate = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWithValue(repo),
          chatConnectivityProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VideoViewerScreen(videos: [_video()], initialIndex: 0),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byKey(const ValueKey('chat-blur-preview')), findsOneWidget);

    repo.signMediaUrlGate!.complete();
  });

  group('the player poster', () {
    test('is the poster file on this phone first', () {
      final dir = Directory.systemTemp.createTempSync('viewer_poster');
      addTearDown(() => dir.deleteSync(recursive: true));
      final own = File('${dir.path}/own.jpg')..writeAsBytesSync([1]);
      expect(
        viewerPosterSource(
          _video(localThumbnailPath: own.path, signedThumbnailUrl: 'https://x'),
        ),
        own.path,
      );
    });

    test('then the disk cache under its storage key', () {
      final dir = Directory.systemTemp.createTempSync('viewer_poster');
      addTearDown(() => dir.deleteSync(recursive: true));
      final cached = File('${dir.path}/cached.jpg')..writeAsBytesSync([1]);
      ChatPosterPrewarmer.debugRememberReadyPosterPath(
        'chat-media/rel/v1.jpg',
        cached.path,
      );
      expect(
        viewerPosterSource(_video(signedThumbnailUrl: 'https://x')),
        cached.path,
      );
    });

    test('and only then the signed link', () {
      expect(
        viewerPosterSource(
          _video(
            localThumbnailPath: '/gone/own.jpg',
            signedThumbnailUrl: 'https://x',
          ),
        ),
        'https://x',
      );
    });
  });
}
