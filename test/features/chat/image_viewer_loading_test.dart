// Owner 2026-12-12: opening a photo shows no spinner and no shimmer. The
// viewer starts on the photo's own blur (or the bubble's picture, already in
// memory) and the full picture fades in over it.
import 'dart:async';

import 'package:attune/core/ui/motion/shimmer.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/presentation/screens/image_viewer_screen.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  testWidgets('a photo still on its way opens on its blur, no spinner', (
    tester,
  ) async {
    final repo = FakeChatRepository(currentUserId: 'me')
      ..signMediaUrlGate = Completer<void>();
    final message = Message(
      id: 'm1',
      clientMessageId: 'client-m1',
      relationshipId: 'relationship',
      senderId: 'partner',
      content: '',
      createdAt: DateTime(2026, 12, 12, 12),
      status: MessageStatus.sent,
      isMine: false,
      mediaKey: 'chat-media/rel/m1.jpg',
      mediaType: 'image',
      mediaWidth: 1200,
      mediaHeight: 1600,
      mediaBlurhash: 'LEHV6nWB2yk8pyo0adR*.7kCMdnj',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWithValue(repo),
          chatConnectivityProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ImageViewerScreen(images: [message], initialIndex: 0),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Shimmer), findsNothing);
    expect(find.byKey(const ValueKey('chat-blur-preview')), findsOneWidget);

    repo.signMediaUrlGate!.complete();
  });
}
