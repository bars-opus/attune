import 'dart:async';
import 'dart:io';

import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/services/chat_blurhash.dart';
import 'package:attune/features/chat/domain/services/chat_poster_prewarmer.dart';
import 'package:attune/features/chat/domain/services/chat_video_preparer.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:file/file.dart' as file_system;
import 'package:file/local.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'support/chat_test_harness.dart';

/// A minimal fake path_provider so File-backed tests don't need a real
/// platform channel. Only getTemporaryDirectory is used by this test.
class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform(this.tempDir);
  final Directory tempDir;

  @override
  Future<String?> getTemporaryPath() async => tempDir.path;
}

/// Bundles a booted controller with a live view of its state.
class _Booted {
  _Booted(this.controller, this.container, this.conversation);
  final ChatController controller;
  final ProviderContainer container;
  final Conversation conversation;

  ChatState get state => container.read(chatControllerProvider(conversation));
}

class _PosterSeedCacheManager implements BaseCacheManager {
  _PosterSeedCacheManager(this.targetPath);

  final String targetPath;

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async => null;

  @override
  Future<file_system.File> putFileStream(
    String url,
    Stream<List<int>> source, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) async {
    final target = const LocalFileSystem().file(targetPath);
    final sink = target.openWrite();
    await sink.addStream(source);
    await sink.close();
    return target;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used');
}

class _BlockingPosterCacheManager implements BaseCacheManager {
  _BlockingPosterCacheManager(this.posterPath);

  final String posterPath;
  final lookupStarted = Completer<void>();
  final releaseLookup = Completer<void>();

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async {
    if (!lookupStarted.isCompleted) lookupStarted.complete();
    await releaseLookup.future;
    return FileInfo(
      const LocalFileSystem().file(posterPath),
      FileSource.Cache,
      DateTime.now().add(const Duration(days: 7)),
      key,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used');
}

class _BlockingPromotionCacheManager implements BaseCacheManager {
  _BlockingPromotionCacheManager(this.directory);

  final Directory directory;
  final started = Completer<void>();
  final release = Completer<void>();
  int _writes = 0;

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async => null;

  @override
  Future<file_system.File> putFileStream(
    String url,
    Stream<List<int>> source, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    final target = const LocalFileSystem().file(
      p.join(directory.path, 'promoted_${_writes++}.$fileExtension'),
    );
    final sink = target.openWrite();
    await sink.addStream(source);
    await sink.close();
    return target;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used');
}

void main() {
  const userId = 'user-a';
  const relId = 'rel-1';

  late Directory tempDir;

  setUp(() async {
    ChatPosterPrewarmer.debugClearReadyPosterPaths();
    tempDir = await Directory.systemTemp.createTemp('video_msg_test');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
  });

  tearDown(() async {
    ChatPosterPrewarmer.debugClearReadyPosterPaths();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<_Booted> boot(
    FakeChatRepository repo, {
    Conversation? conversation,
    BaseCacheManager? posterCache,
  }) async {
    final effectivePosterCache =
        posterCache ??
        _PosterSeedCacheManager(
          p.join(tempDir.path, 'poster_cache_${identityHashCode(repo)}.jpg'),
        );
    final container = buildChatContainer(
      repository: repo,
      userId: userId,
      extraOverrides: [
        chatPosterPrewarmerProvider.overrideWithValue(
          ChatPosterPrewarmer(
            repository: repo,
            cacheManager: effectivePosterCache,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final convo = conversation ?? activeConversation(relId);
    repo.conversationOverride = convo;
    final controller = container.read(chatControllerProvider(convo).notifier);
    // Let _init() (cache read, refresh, load, subscribe) settle.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return _Booted(controller, container, convo);
  }

  /// Waits (bounded, 5 s) for [done] instead of a fixed delay: the send and
  /// its media settlement run real file IO, which a loaded full-suite run
  /// slows past any fixed gate.
  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 500 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  Future<String> writeFile(String name, {int bytes = 128}) async {
    final path = p.join(tempDir.path, name);
    final file = File(path);
    await file.writeAsBytes(List.filled(bytes, 1));
    return path;
  }

  test(
    'cold history publishes before optional poster discovery completes',
    () async {
      const posterKey = 'chat-media/rel-1/recent-poster.jpg';
      final posterPath = await writeFile('recent_cached_poster.jpg');
      final posterCache = _BlockingPosterCacheManager(posterPath);
      final repo = FakeChatRepository(currentUserId: userId);
      final conversation = activeConversation(relId);
      repo.conversationOverride = conversation;
      repo.serverMessages['recent-video'] = Message(
        id: 'recent-video',
        clientMessageId: 'cid-recent-video',
        relationshipId: relId,
        senderId: userId,
        content: '',
        createdAt: DateTime.now(),
        mediaKey: 'chat-media/rel-1/recent.mp4',
        mediaType: 'video',
        mediaThumbnailKey: posterKey,
        mediaDurationMs: 4200,
        mediaWidth: 1280,
        mediaHeight: 720,
        status: MessageStatus.sent,
        isMine: true,
      );
      final container = buildChatContainer(
        repository: repo,
        userId: userId,
        extraOverrides: [
          chatPosterPrewarmerProvider.overrideWithValue(
            ChatPosterPrewarmer(repository: repo, cacheManager: posterCache),
          ),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() {
        if (!posterCache.releaseLookup.isCompleted) {
          posterCache.releaseLookup.complete();
        }
      });

      container.read(chatControllerProvider(conversation).notifier);
      await posterCache.lookupStarted.future;

      final whileDiscovering = container.read(
        chatControllerProvider(conversation),
      );
      expect(whileDiscovering.messages.single.id, 'recent-video');

      posterCache.releaseLookup.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final loaded = container.read(chatControllerProvider(conversation));
      expect(loaded.messages.single.id, 'recent-video');
      expect(ChatPosterPrewarmer.readyPathFor(posterKey), posterPath);
    },
  );

  group('sendVideoMessage', () {
    test(
      'missing local video file sets state.error and does not queue',
      () async {
        final repo = FakeChatRepository(currentUserId: userId);
        final b = await boot(repo);
        final thumbPath = await writeFile('poster.jpg');

        await b.controller.sendVideoMessage(
          localPath: p.join(tempDir.path, 'does_not_exist.mp4'),
          durationMs: 2000,
          thumbnailLocalPath: thumbPath,
          width: 1280,
          height: 720,
        );

        expect(b.state.messages, isEmpty);
        expect(b.state.error, isNotNull);
        expect(repo.sendCallCount, 0);
      },
    );

    test('missing thumbnail file (video exists, poster does not) sets '
        'state.error and does not queue', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final b = await boot(repo);
      final videoPath = await writeFile('clip.mp4');

      await b.controller.sendVideoMessage(
        localPath: videoPath,
        durationMs: 2000,
        thumbnailLocalPath: p.join(tempDir.path, 'no_poster.jpg'),
        width: 1280,
        height: 720,
      );

      expect(b.state.messages, isEmpty);
      expect(b.state.error, isNotNull);
      expect(repo.sendCallCount, 0);
    });

    test('duration over max sets state.error and does not queue', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final b = await boot(repo);
      final videoPath = await writeFile('too_long.mp4');
      final thumbPath = await writeFile('poster_long.jpg');

      await b.controller.sendVideoMessage(
        localPath: videoPath,
        durationMs: ChatVideoPreparer.maxDuration.inMilliseconds + 1000,
        thumbnailLocalPath: thumbPath,
        width: 1280,
        height: 720,
      );

      expect(b.state.messages, isEmpty);
      expect(b.state.error, isNotNull);
      expect(repo.sendCallCount, 0);
    });

    test(
      'duration under min returns silently with no error and no queued message',
      () async {
        final repo = FakeChatRepository(currentUserId: userId);
        final b = await boot(repo);
        final videoPath = await writeFile('too_short.mp4');
        final thumbPath = await writeFile('poster_short.jpg');

        await b.controller.sendVideoMessage(
          localPath: videoPath,
          durationMs: ChatVideoPreparer.minDuration.inMilliseconds - 100,
          thumbnailLocalPath: thumbPath,
          width: 1280,
          height: 720,
        );

        expect(b.state.messages, isEmpty);
        expect(b.state.error, isNull);
        expect(repo.sendCallCount, 0);
      },
    );

    test('a valid send produces exactly one optimistic message with '
        'mediaType video, hasVideo true, status sending, matching '
        'width/height', () async {
      final repo = FakeChatRepository(currentUserId: userId)
        // Artificial delay so we can observe the optimistic (sending) state
        // before the fake "server" acknowledges, mirroring
        // chat_state_send_voice_message_test.dart's pattern.
        ..sendDelay = const Duration(milliseconds: 200);
      final b = await boot(repo);
      final videoPath = await writeFile('valid.mp4');
      final thumbPath = await writeFile('valid_poster.jpg');

      final future = b.controller.sendVideoMessage(
        localPath: videoPath,
        durationMs: 4200,
        thumbnailLocalPath: thumbPath,
        width: 1280,
        height: 720,
      );

      // Local publication is synchronous. Disk persistence and upload start
      // only after callers have had a chance to paint this row.
      final messages = b.state.messages;
      expect(messages, hasLength(1));
      final message = messages.single;
      expect(message.mediaType, 'video');
      expect(message.hasVideo, isTrue);
      expect(message.status, MessageStatus.sending);
      expect(message.mediaDurationMs, 4200);
      expect(message.mediaWidth, 1280);
      expect(message.mediaHeight, 720);

      await future;
      await Future<void>.delayed(const Duration(milliseconds: 250));

      // Video's two-intent upload (video + thumbnail) both go through
      // createMediaUploadIntent/uploadChatMedia on the fake repository. The
      // canonical message sends successfully here, which at minimum proves
      // the two-intent path doesn't throw or block a normal send. The
      // thumbnail-upload-failure-is-non-fatal distinction from
      // _attemptSend's two-intent branch, and the inverse (a video-upload
      // failure aborting the whole send), are covered by the two tests
      // below using FakeChatRepository.mediaCallFailures.
      expect(repo.sendCallCount, 1);
    });

    test('a video carries its poster\'s preview code; a view-once one '
        'never does (owner 2026-12-12)', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final b = await boot(repo);
      final videoPath = await writeFile('hash.mp4');
      final posterPath = p.join(tempDir.path, 'hash_poster.png');
      File(posterPath).writeAsBytesSync(
        img.encodePng(img.Image(width: 40, height: 30)..clear(img.ColorRgb8(200, 80, 40))),
      );

      await b.controller.sendVideoMessage(
        localPath: videoPath,
        durationMs: 4200,
        thumbnailLocalPath: posterPath,
        width: 1280,
        height: 720,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      // Its own files: the first send's staging is cleaned once it lands.
      final oncePoster = p.join(tempDir.path, 'once_poster.png');
      File(oncePoster).writeAsBytesSync(File(posterPath).existsSync()
          ? File(posterPath).readAsBytesSync()
          : img.encodePng(img.Image(width: 40, height: 30)));
      await b.controller.sendEphemeralVideoMessage(
        localPath: await writeFile('once.mp4'),
        durationMs: 4200,
        thumbnailLocalPath: oncePoster,
        width: 1280,
        height: 720,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(repo.sentBlurhashes, hasLength(2));
      expect(ChatBlurhash.isValid(repo.sentBlurhashes.first ?? ''), isTrue);
      expect(repo.sentBlurhashes.last, isNull, reason: 'view-once');
    });

    test('a poster that is not a picture still sends, with no code', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final b = await boot(repo);

      await b.controller.sendVideoMessage(
        localPath: await writeFile('nohash.mp4'),
        durationMs: 4200,
        thumbnailLocalPath: await writeFile('nohash_poster.jpg'),
        width: 1280,
        height: 720,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(repo.sendCallCount, 1);
      expect(repo.sentBlurhashes, [null]);
    });

    test('thumbnail upload failure (2nd intent) is non-fatal: send still '
        'completes with a null mediaThumbnailKey', () async {
      final repo = FakeChatRepository(currentUserId: userId)
        // Call order inside _attemptSend's two-intent video branch: 1 =
        // video createMediaUploadIntent, 2 = video uploadChatMedia, 3 =
        // thumbnail createMediaUploadIntent, 4 = thumbnail uploadChatMedia.
        // Failing call 3 exercises the thumbnail intent request itself
        // failing (caught locally, non-fatal).
        ..mediaCallFailures[3] = Exception('thumbnail intent failed');
      final b = await boot(repo);
      final videoPath = await writeFile('valid.mp4');
      final thumbPath = await writeFile('valid_poster.jpg');

      await b.controller.sendVideoMessage(
        localPath: videoPath,
        durationMs: 4200,
        thumbnailLocalPath: thumbPath,
        width: 1280,
        height: 720,
      );
      await until(
        () =>
            b.state.messages.length == 1 &&
            b.state.messages.single.status == MessageStatus.sent,
      );

      // The send still completed: exactly one canonical message landed via
      // sendTextMessage, and no error was surfaced to state.
      expect(repo.sendCallCount, 1);
      expect(b.state.error, isNull);
      final messages = b.state.messages;
      expect(messages, hasLength(1));
      final message = messages.single;
      expect(message.status, MessageStatus.sent);
      expect(message.mediaType, 'video');
      // The thumbnail upload failed, so no thumbnail key reached
      // sendTextMessage — mirrors a video message that simply has no
      // poster image.
      expect(message.mediaThumbnailKey, isNull);

      // ...but the sender must still SEE a poster. The canonical row has no
      // thumbnail key, so the locally-extracted frame is the only poster in
      // existence — it has to survive the optimistic->canonical swap, or the
      // bubble renders a permanently blank grey tile.
      expect(message.localThumbnailPath, thumbPath);
      // And the staged file itself must still be on disk, since deleting it
      // is what previously made the blank tile unrecoverable across restarts.
      expect(File(thumbPath).existsSync(), isTrue);
    });

    test(
      'a successful thumbnail upload still reclaims the staged poster file',
      () async {
        final repo = FakeChatRepository(currentUserId: userId);
        final cachedPosterPath = p.join(tempDir.path, 'cached_poster.jpg');
        final b = await boot(
          repo,
          posterCache: _PosterSeedCacheManager(cachedPosterPath),
        );
        final videoPath = await writeFile('valid.mp4');
        final thumbPath = await writeFile('valid_poster.jpg');

        await b.controller.sendVideoMessage(
          localPath: videoPath,
          durationMs: 4200,
          thumbnailLocalPath: thumbPath,
          width: 1280,
          height: 720,
        );
        // The settlement's last step: the staged poster is deleted.
        await until(() => !File(thumbPath).existsSync());

        // The server has its own copy now, so the staged file is redundant.
        // Guards the retention above from becoming an unconditional leak that
        // grows staging storage on every video ever sent.
        final message = b.state.messages.single;
        expect(message.mediaThumbnailKey, isNotNull);
        expect(File(thumbPath).existsSync(), isFalse);
        expect(message.localThumbnailPath, cachedPosterPath);
        expect(File(cachedPosterPath).existsSync(), isTrue);
        expect(
          ChatPosterPrewarmer.readyPathFor(message.mediaThumbnailKey),
          cachedPosterPath,
        );
      },
    );

    test(
      'ack publishes canonical media before background cache promotion',
      () async {
        final repo = FakeChatRepository(currentUserId: userId);
        final promotionCache = _BlockingPromotionCacheManager(tempDir);
        addTearDown(() {
          if (!promotionCache.release.isCompleted) {
            promotionCache.release.complete();
          }
        });
        final b = await boot(repo, posterCache: promotionCache);
        final videoPath = await writeFile('handoff.mp4');
        final thumbPath = await writeFile('handoff_poster.jpg');

        await b.controller.sendVideoMessage(
          localPath: videoPath,
          durationMs: 4200,
          thumbnailLocalPath: thumbPath,
          width: 1280,
          height: 720,
        );
        await promotionCache.started.future;

        final acknowledged = b.state.messages.single;
        expect(acknowledged.status, MessageStatus.sent);
        expect(acknowledged.id, isNot(startsWith('_local_')));
        expect(acknowledged.localMediaPath, videoPath);
        expect(acknowledged.localThumbnailPath, thumbPath);
        expect(File(videoPath).existsSync(), isTrue);
        expect(File(thumbPath).existsSync(), isTrue);

        promotionCache.release.complete();
        // Poll for the settlement's last step (staging deleted) instead of
        // a fixed delay: under a loaded full-suite run 50 ms was not
        // always enough, and the container was disposed mid-settlement.
        await until(() => !File(thumbPath).existsSync());

        final settled = b.state.messages.single;
        expect(settled.localMediaPath, isNot(videoPath));
        expect(settled.localThumbnailPath, isNot(thumbPath));
        expect(File(videoPath).existsSync(), isFalse);
        expect(File(thumbPath).existsSync(), isFalse);
        expect(File(settled.localMediaPath!).existsSync(), isTrue);
        expect(File(settled.localThumbnailPath!).existsSync(), isTrue);
      },
    );

    test(
      'a chat closed mid-promotion settles nothing and throws nothing',
      () async {
        final repo = FakeChatRepository(currentUserId: userId);
        final promotionCache = _BlockingPromotionCacheManager(tempDir);
        addTearDown(() {
          if (!promotionCache.release.isCompleted) {
            promotionCache.release.complete();
          }
        });
        final b = await boot(repo, posterCache: promotionCache);
        final videoPath = await writeFile('closed.mp4');
        final thumbPath = await writeFile('closed_poster.jpg');

        await b.controller.sendVideoMessage(
          localPath: videoPath,
          durationMs: 4200,
          thumbnailLocalPath: thumbPath,
          width: 1280,
          height: 720,
        );
        await promotionCache.started.future;

        // The screen goes away while the video bytes are being promoted.
        b.container.dispose();
        promotionCache.release.complete();
        // Long enough for the promotion and every step after it to run;
        // any provider read after dispose is an uncaught error here.
        for (var i = 0; i < 20; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        // The poster's staging copy stays: the cached canonical row still
        // points at it, and the next open's settlement owns it.
        expect(File(thumbPath).existsSync(), isTrue);
      },
    );

    test('video upload failure (1st intent) aborts the whole send: no '
        'canonical message reaches sendTextMessage, message stays queued '
        'for retry rather than silently disappearing', () async {
      final repo = FakeChatRepository(currentUserId: userId)
        // Failing call 1 (the video's own createMediaUploadIntent) must
        // abort the send entirely, before the thumbnail's intent (call 3,
        // which never happens here since the outer try/catch in
        // _attemptSend catches this failure before reaching that branch)
        // and before sendTextMessage are ever reached.
        ..mediaCallFailures[1] = Exception('video intent failed');
      final b = await boot(repo);
      final videoPath = await writeFile('valid.mp4');
      final thumbPath = await writeFile('valid_poster.jpg');

      await b.controller.sendVideoMessage(
        localPath: videoPath,
        durationMs: 4200,
        thumbnailLocalPath: thumbPath,
        width: 1280,
        height: 720,
      );
      await until(() => b.state.error != null);

      // sendTextMessage (which increments sendCallCount) was never reached —
      // the whole send aborted at the first (video) intent failure, unlike
      // the thumbnail-only failure above.
      expect(repo.sendCallCount, 0);
      expect(b.state.error, isNotNull);
      // The optimistic message survives as queued (for automatic retry),
      // not silently dropped and not marked failed on this first attempt.
      final messages = b.state.messages;
      expect(messages, hasLength(1));
      expect(messages.single.status, MessageStatus.queued);
    });
  });
}
