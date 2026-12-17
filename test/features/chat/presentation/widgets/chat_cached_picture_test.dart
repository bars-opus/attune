// Owner 2026-12-12: a photo already on this phone paints at once, with no
// loading shimmer and no wait for a signed link — the WhatsApp behaviour.
import 'dart:io';

import 'package:attune/features/chat/domain/services/chat_poster_prewarmer.dart';
import 'package:attune/features/chat/presentation/widgets/chat_cached_picture.dart';
import 'package:attune/features/chat/presentation/widgets/resolved_media_url.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file/local.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

const _key = 'chat-media/rel-1/p1.jpg';

String? _filePath(WidgetTester tester) {
  for (final image in tester.widgetList<Image>(find.byType(Image))) {
    var provider = image.image;
    if (provider is ResizeImage) provider = provider.imageProvider;
    if (provider is FileImage) return provider.file.path;
  }
  return null;
}

class _DiskOnly implements BaseCacheManager {
  _DiskOnly(this.files);
  final Map<String, String> files;
  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async {
    final path = files[key];
    if (path == null) return null;
    return FileInfo(
      const LocalFileSystem().file(path),
      FileSource.Cache,
      DateTime.now().add(const Duration(days: 7)),
      key,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(
  WidgetTester tester, {
  String? localPath,
  List<Override> overrides = const [],
  int? decodeWidth,
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: ChatCachedPicture(
            mediaKey: _key,
            localPath: localPath,
            signedUrl: null,
            width: 220,
            height: 220,
            decodeWidth: decodeWidth,
            placeholder: const ColoredBox(
              key: ValueKey('placeholder'),
              color: Colors.grey,
            ),
            error: const SizedBox(key: ValueKey('error')),
          ),
        ),
      ),
    ),
  );
}

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    ChatPosterPrewarmer.debugClearReadyPosterPaths();
    dir = Directory.systemTemp.createTempSync('cached_picture');
    file = File('${dir.path}/p1.jpg')..writeAsBytesSync([0, 1, 2]);
  });

  tearDown(() {
    ChatPosterPrewarmer.debugClearReadyPosterPaths();
    dir.deleteSync(recursive: true);
  });

  testWidgets('a photo on this phone paints from the file on the first '
      'frame, with no link to sign', (tester) async {
    ChatPosterPrewarmer.debugRememberReadyPosterPath(_key, file.path);

    await _pump(tester);

    expect(_filePath(tester), file.path);
    expect(find.byType(ResolvedMediaUrl), findsNothing);
  });

  testWidgets('found on the phone after the tile mounted: switches to the '
      'file', (tester) async {
    await _pump(tester);
    expect(find.byType(ResolvedMediaUrl), findsOneWidget);

    ChatPosterPrewarmer.debugRememberReadyPosterPath(_key, file.path);
    await tester.pump();

    expect(_filePath(tester), file.path);
    expect(find.byType(ResolvedMediaUrl), findsNothing);
  });

  testWidgets('the sender\'s own file wins over the cache', (tester) async {
    final own = File('${dir.path}/own.jpg')..writeAsBytesSync([0]);
    ChatPosterPrewarmer.debugRememberReadyPosterPath(_key, file.path);

    await _pump(tester, localPath: own.path);

    expect(_filePath(tester), own.path);
  });

  testWidgets('while loading it shows the calm placeholder, never a '
      'shimmer', (tester) async {
    await _pump(tester);

    expect(find.byKey(const ValueKey('placeholder')), findsWidgets);
    expect(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == 'Shimmer'),
      findsNothing,
    );
  });

  testWidgets('not found by chat-open discovery: the tile looks on disk '
      'itself before waiting on a link (review 2026-12-12)', (tester) async {
    final prewarmer = ChatPosterPrewarmer(
      repository: FakeChatRepository(currentUserId: 'me'),
      cacheManager: _DiskOnly({_key: file.path}),
    );

    await _pump(
      tester,
      overrides: [chatPosterPrewarmerProvider.overrideWithValue(prewarmer)],
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();

    expect(_filePath(tester), file.path);
  });

  testWidgets('a photo first shown from the network this session is drawn '
      'from memory when you come back, not decoded from disk again', (
    tester,
  ) async {
    ChatPosterPrewarmer.debugRememberReadyPosterPath(_key, file.path);
    final network = ResizeImage(
      CachedNetworkImageProvider('', cacheKey: _key),
      width: 440,
    );
    final image = await tester.runAsync(() => createTestImage());
    final cacheKey = await network.obtainKey(ImageConfiguration.empty);
    PaintingBinding.instance.imageCache.putIfAbsent(
      cacheKey,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image!)),
      ),
    );
    addTearDown(PaintingBinding.instance.imageCache.clear);

    await _pump(tester, decodeWidth: 440);

    expect(_filePath(tester), isNull);
    final drawn = tester.widget<Image>(find.byType(Image)).image;
    expect(drawn, isA<ResizeImage>());
    expect((drawn as ResizeImage).imageProvider, network.imageProvider);
    expect(drawn.width, 440);
  });

  testWidgets('a sent photo handing over from its staging file to its cached '
      'copy keeps showing, no blink (review 2026-12-12)', (tester) async {
    final staged = File('${dir.path}/staged.jpg')..writeAsBytesSync([0]);
    final image = await tester.runAsync(() => createTestImage());
    PaintingBinding.instance.imageCache.putIfAbsent(
      FileImage(staged),
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image!)),
      ),
    );
    addTearDown(PaintingBinding.instance.imageCache.clear);

    await _pump(tester, localPath: staged.path);
    expect(_filePath(tester), staged.path);

    // Acknowledged: the same picture, now from its cached copy, which has
    // not decoded yet.
    await _pump(tester, localPath: file.path);
    await tester.pump();

    expect(_filePath(tester), file.path);
    expect(find.byKey(const ValueKey('chat-picture-waiting')), findsNothing);
    expect(find.byKey(const ValueKey('placeholder')), findsNothing);
  });
}
