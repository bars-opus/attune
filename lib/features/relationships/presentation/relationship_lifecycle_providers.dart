import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/settings/data/chat_background_photo.dart';
import 'package:attune/features/chat/presentation/widgets/chat_pattern_greeting.dart';
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart';
import 'package:attune/features/relationships/domain/relationship_lifecycle.dart';
import 'package:attune/features/safety/presentation/safety_lock_controller.dart';
import 'package:attune/features/stories/data/story_device_wipe.dart';
import 'package:attune/features/together/data/together_device_surfaces.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final relationshipLifecycleServiceProvider =
    Provider<RelationshipLifecycleService>(
      (_) => RelationshipLifecycleService(),
    );

/// The caller's paused, ended or archived shared space, or null (Spec 3a).
final relationshipLifecycleProvider =
    FutureProvider.autoDispose<RelationshipLifecycle?>(
      (ref) => ref.watch(relationshipLifecycleServiceProvider).fetchLifecycle(),
    );

final lifecycleClockProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

/// The home-screen card, lock-screen plan and calendar copy (F1 (6)), and
/// since stories Wave 4 the story caches on this phone (05 #6).
final lifecycleClearSurfacesProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => clearLifecycleDeviceSurfaces(
        stories: () => clearStoryDeviceState(ref),
        // The live setting too, so the open chat drops the photo now.
        chatBackground: () async {
          await ref.read(chatBackgroundPhotoProvider.notifier).clear();
          await clearChatBackgroundPhoto();
        },
      ),
);

/// Each part on its own: a failure in one never skips the other. The
/// stories part is bounded, so the ended sheet is never held behind it.
Future<void> clearLifecycleDeviceSurfaces({
  Future<void> Function() together = clearTogetherDeviceSurfaces,
  Future<void> Function() stories = clearStoryDeviceCaches,
  Future<void> Function() chatPatterns = clearChatPatternGreetings,
  Future<void> Function() chatBackground = clearChatBackgroundPhoto,
}) async {
  try {
    await together();
  } catch (_) {}
  try {
    await Future.sync(stories).timeout(const Duration(seconds: 3));
  } catch (_) {}
  // The chat's day-greeting records name the couple's dates.
  try {
    await Future.sync(chatPatterns).timeout(const Duration(seconds: 3));
  } catch (_) {}
  // Your own chat photo (owner 2026-12-10): never a photo of an ex
  // waiting behind the chat.
  try {
    await Future.sync(chatBackground).timeout(const Duration(seconds: 3));
  } catch (_) {}
}

final lifecycleUserIdProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider)?.id,
);

/// True while the app is open (not checking, not behind the Safety PIN).
final lifecycleLockOpenProvider = Provider<bool>(
  (ref) => ref.watch(safetyLockProvider) == SafetyLockState.open,
);
