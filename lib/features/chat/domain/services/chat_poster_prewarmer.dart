import 'dart:async';
import 'dart:io' as io;

import 'package:attune/features/chat/data/repositories/chat_repository.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/utils/chat_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path/path.dart' as p;

/// Downloads video posters and photos into the disk cache ahead of the
/// tiles that display them, and hands tiles a ready file path so a picture
/// already on this phone paints on its first frame with no signing round
/// trip (photos joined posters 2026-12-12: re-opening a chat used to
/// shimmer every photo while a fresh link was signed).
///
/// Without this, the first fetch of a poster begins when its tile mounts,
/// which is one or two frames AFTER the message list is already on screen —
/// so the tile necessarily paints a placeholder first and the poster appears
/// a beat later. That is the residual flash that survives once the tile
/// itself is doing everything right: the tile cannot paint bytes that have
/// not been fetched, and nothing had asked for them yet.
///
/// It matters most on the RECEIVING side, which never had a local copy of
/// the poster the way a sender does. Prewarming closes that gap: by the time
/// tiles mount, [VideoMessageThumbnail]'s by-key disk lookup hits and paints
/// on its first frame.
///
/// Every failure is swallowed. A poster that does not prewarm simply loads
/// the way it did before — later, through the tile's own path — so this is
/// strictly an accelerator and never a new way for the chat to break.
class ChatPosterPrewarmer {
  ChatPosterPrewarmer({
    required ChatRepository repository,
    BaseCacheManager? cacheManager,
  }) : _repository = repository,
       _injectedCacheManager = cacheManager;

  final ChatRepository _repository;
  final BaseCacheManager? _injectedCacheManager;
  BaseCacheManager? _resolvedCacheManager;

  /// Cache-manager metadata is asynchronous, but widget construction is not.
  /// This bounded registry bridges that gap: startup discovers disk hits
  /// before publishing cached messages, then video tiles can obtain a local
  /// file path synchronously for their first paint.
  static final Map<String, String> _readyPosterPaths = {};
  static const int _readyPathLimit = 512;

  /// Notifies when a new ready path is known, so a tile that mounted
  /// before discovery finished can switch to the file.
  static final Listenable readyPaths = _readyRevision;
  static final ValueNotifier<int> _readyRevision = ValueNotifier<int>(0);

  static String? readyPathFor(String? key) {
    if (key == null) return null;
    final path = _readyPosterPaths[key];
    if (path == null) return null;
    if (io.File(path).existsSync()) return path;
    _readyPosterPaths.remove(key);
    return null;
  }

  /// Bumped on sign-out: work begun before it never registers a path.
  static int _generation = 0;

  /// Keys removed with their message (delete for everyone, a purge): a
  /// download or lookup still in flight for one never brings it back.
  static final Set<String> _forgotten = {};
  static const int _forgottenLimit = 1024;

  /// Whether a path for [key], from work begun in [generation], may still
  /// be handed out.
  static bool _stillWanted(String key, int generation) =>
      generation == _generation && !_forgotten.contains(key);

  static void _rememberReadyPath(String key, String path) {
    if (_forgotten.contains(key)) return;
    if (_readyPosterPaths[key] == path) return;
    if (_readyPosterPaths.length >= _readyPathLimit &&
        !_readyPosterPaths.containsKey(key)) {
      _readyPosterPaths.remove(_readyPosterPaths.keys.first);
    }
    _readyPosterPaths[key] = path;
    _readyRevision.value++;
  }

  /// Sign-out (I3): no path into the previous person's posters is kept.
  /// Work still in flight for them registers nothing (review 2026-12-12).
  static void forgetAllReadyPosterPaths() {
    _readyPosterPaths.clear();
    _forgotten.clear();
    _generation++;
  }

  /// A removed message's poster or photo (I3): its path is no longer handed
  /// out, now or by a download already under way.
  static void forgetReadyPosterPath(String key) {
    _readyPosterPaths.remove(key);
    if (_forgotten.length >= _forgottenLimit) {
      _forgotten.remove(_forgotten.first);
    }
    _forgotten.add(key);
  }

  @visibleForTesting
  static void debugClearReadyPosterPaths() {
    _readyPosterPaths.clear();
    _forgotten.clear();
  }

  @visibleForTesting
  static void debugRememberReadyPosterPath(String key, String path) =>
      _rememberReadyPath(key, path);

  /// Built on first use rather than in the constructor: DefaultCacheManager
  /// reaches for a platform channel, which throws in pure-Dart tests where
  /// no binding exists. The provider constructs this eagerly at app scope,
  /// so an eager cache manager broke every ChatController test that merely
  /// read the provider — without any of them prewarming anything.
  BaseCacheManager get _cacheManager =>
      _injectedCacheManager ??
      (_resolvedCacheManager ??= DefaultCacheManager());

  /// Storage keys already attempted this session, so repeated loads of the
  /// same conversation don't re-sign and re-check keys already handled.
  final Set<String> _attempted = {};
  int _attemptedGeneration = _generation;

  /// How many posters to fetch at once. Enough to cover a screenful without
  /// putting a burst of signing requests on the wire during chat open, which
  /// competes with the message fetch the user is actually waiting on.
  static const int _concurrency = 4;

  /// Only the newest posters are worth prewarming — those are the ones on
  /// screen when the chat opens. Older ones prewarm naturally if the user
  /// scrolls to them.
  static const int _maxPerPass = 24;

  /// Photos are larger than posters (up to 800 KB each), so fewer are
  /// fetched ahead: about a screenful when the chat opens.
  static const int maxPhotosPerPass = 12;

  /// Discovers posters and photos already on disk without signing or
  /// downloading anything. The chat runs it right after publishing its
  /// stored messages; a tile already mounted hears [readyPaths] and
  /// switches to the file.
  ///
  /// Every picture in [messages], not just the newest (review 2026-12-12):
  /// a disk lookup is cheap and never touches the network, and an older
  /// photo already on this phone should not wait on a signed link.
  Future<void> discoverCached(List<Message> messages) async {
    final keys = _posterKeys(messages, capped: false);
    await Future.wait(keys.map(_discoverOne));
  }

  /// One key's disk lookup, also for a tile that mounted before discovery
  /// reached it ([ChatCachedPicture]). Never throws.
  Future<void> discover(String key) => _discoverOne(key);

  Future<void> _discoverOne(String key) async {
    final generation = _generation;
    try {
      final info = await _cacheManager.getFileFromCache(key);
      if (info != null && _stillWanted(key, generation)) {
        _rememberReadyPath(key, info.file.path);
      }
    } catch (error) {
      ChatLog.e('poster cache discovery failed (non-fatal)', error);
    }
  }

  /// Copies a freshly-generated local poster into the stable cache entry used
  /// by every later signed URL. Returns the durable cache path; callers keep
  /// the staging file when this fails so the current tile never loses its
  /// only paintable frame.
  Future<String?> cacheLocalPoster({
    required String key,
    required String localPath,
  }) => cacheLocalFile(key: key, localPath: localPath);

  /// Promotes any just-sent media file into the stable cache entry keyed by
  /// its server storage key. The caller keeps the staging file when this
  /// fails, so acknowledgement can never turn visible local media blank.
  Future<String?> cacheLocalFile({
    required String key,
    required String localPath,
    bool rememberPath = true,
  }) async {
    try {
      final source = io.File(localPath);
      if (!source.existsSync()) return null;
      final extension = p.extension(localPath).replaceFirst('.', '');
      final cached = await _cacheManager.putFileStream(
        key,
        source.openRead(),
        key: key,
        fileExtension: extension.isEmpty ? 'jpg' : extension,
      );
      // Only pictures are drawn from this list; voice and video bytes have
      // their own cache and would only crowd it.
      if (rememberPath) _rememberReadyPath(key, cached.path);
      return cached.path;
    } catch (error) {
      ChatLog.e('local media cache seed failed (non-fatal)', error);
      return null;
    }
  }

  /// A shared file (owner 2026-12-11) on this device: the cached copy, or
  /// a download into the same storage-keyed cache, reporting [onProgress]
  /// (0..1) when the size is known. Null when the file can't be signed
  /// (removed, or the chat is closed). Throws when the download fails.
  Future<String?> cachedOrDownloadFile(
    String key, {
    ValueChanged<double>? onProgress,
  }) async {
    final cache = _cacheManager;
    final existing = await cache.getFileFromCache(key);
    if (existing != null && existing.file.existsSync()) {
      return existing.file.path;
    }
    final url = await _repository.createSignedMediaUrl(key);
    if (url == null) return null;
    await for (final response in cache.getFileStream(
      url,
      key: key,
      withProgress: true,
    )) {
      if (response is DownloadProgress) {
        final progress = response.progress;
        if (progress != null) onProgress?.call(progress);
      } else if (response is FileInfo) {
        return response.file.path;
      }
    }
    return null;
  }

  /// Fetches posters for any video messages in [messages] not already
  /// cached. Safe to call repeatedly; returns once the pass is done.
  Future<void> prewarm(List<Message> messages) async {
    if (_attemptedGeneration != _generation) {
      // Signed out since: the next person's pictures start fresh.
      _attempted.clear();
      _attemptedGeneration = _generation;
    }
    final keys =
        _posterKeys(messages).where((key) => _attempted.add(key)).toList();
    if (keys.isEmpty) return;

    for (var i = 0; i < keys.length; i += _concurrency) {
      final batch = keys.skip(i).take(_concurrency);
      await Future.wait(batch.map(_prewarmOne));
    }
  }

  Future<void> _prewarmOne(String key) async {
    final generation = _generation;
    try {
      final cache = _cacheManager;
      // Already on disk from a previous session — the common case after the
      // first run, and the whole reason this is cheap to call on every open.
      final existing = await cache.getFileFromCache(key);
      if (existing != null) {
        if (_stillWanted(key, generation)) {
          _rememberReadyPath(key, existing.file.path);
        }
        return;
      }

      final url = await _repository.createSignedMediaUrl(key);
      if (url == null) return;
      // Stored under the STABLE storage key, not the signed URL, so the
      // tile's own by-key lookup finds it and a later re-sign still hits
      // the same entry.
      final downloaded = await cache.downloadFile(url, key: key);
      if (!_stillWanted(key, generation)) {
        // Deleted, or signed out, while it downloaded: its bytes go too.
        await cache.removeFile(key);
        return;
      }
      _rememberReadyPath(key, downloaded.file.path);
    } catch (error) {
      // Non-fatal by design: the tile's normal path still applies. The bare
      // catch is deliberate — it takes Error as well as Exception, because a
      // host with no platform binding throws the former out of the cache
      // manager. Prewarming is an optimisation and must never take a caller
      // down with it.
      ChatLog.e('poster prewarm failed (non-fatal)', error);
    }
  }

  List<String> _posterKeys(List<Message> messages, {bool capped = true}) {
    final keys = <String>[];
    var photos = 0;
    // ChatState and the repository both expose newest-first lists. Preserve
    // that order so the capped pass always prepares the videos visible when
    // a conversation opens, rather than spending its budget on old history.
    for (final message in messages) {
      if (capped &&
          keys.length - photos >= _maxPerPass &&
          photos >= maxPhotosPerPass) {
        break;
      }
      // Never a view-once picture, nor one deleted for everyone.
      if (message.isViewOnce || message.isDeleted) continue;
      if (message.mediaType == 'image' || message.mediaType == 'place') {
        // A photo, or a place's photo (never a streak or a view-once one):
        // its own picture. A place without a photo has no key.
        final key = message.mediaKey;
        if (key == null || (capped && photos >= maxPhotosPerPass)) continue;
        if (keys.contains(key)) continue;
        keys.add(key);
        photos++;
        continue;
      }
      final key = message.mediaThumbnailKey;
      if (key == null || (capped && keys.length - photos >= _maxPerPass)) {
        continue;
      }
      if (keys.contains(key)) continue;
      keys.add(key);
    }
    return keys;
  }

  @visibleForTesting
  void debugReset() => _attempted.clear();
}
