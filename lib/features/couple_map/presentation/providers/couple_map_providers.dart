import 'package:attune/core/config/env.dart';
import 'package:attune/core/providers/profile_providers/profile_provider.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:attune/features/couple_map/domain/couple_map_copy.dart';
import 'package:attune/features/couple_map/domain/couple_map_scene.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart' show planningRoute;
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart' show BuildContext, Navigator;
import 'package:attune/features/couple_map/presentation/map/couple_map_controller.dart';
import 'package:attune/features/couple_map/presentation/map/mapbox_couple_map_view.dart';
import 'package:attune/features/couple_map/presentation/widgets/pin_image_renderer.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final coupleMapViewBuilderProvider = Provider<CoupleMapViewBuilder>(
  (ref) => mapboxCoupleMapViewBuilder,
);

/// Empty means no map: the list content shows in its place.
final coupleMapTokenProvider = Provider<String>(
  (ref) => Environment.mapboxAccessToken,
);

final pinImageRendererProvider = Provider<PinImageRenderer>(
  (ref) => sharedPinImageRenderer,
);

/// The couple's date nights and trips with a place, as map pins (owner
/// 2026-12-07);
/// refetched when Planning changes.
final coupleMapPlansProvider = FutureProvider.autoDispose
    .family<List<PlanScenePin>, String>((ref, relationshipId) async {
      ref.listen(planningChangeSignalProvider(relationshipId), (_, __) => ref.invalidateSelf());
      final rows = await ref.watch(planningRepositoryProvider).listMapPlaces(relationshipId);
      return [
        for (final r in rows) PlanScenePin(entryId: r.entryId, at: MapPoint(r.lat, r.lng), kind: r.categoryKey),
      ];
    });

/// Opens a plan from its map pin. A seam for tests.
final coupleMapOpenPlanProvider =
    Provider<void Function(BuildContext context, String relationshipId, String entryId)>(
      (ref) => (context, relationshipId, entryId) => Navigator.of(context).push(
        planningRoute(PlanningEntryScreen(relationshipId: relationshipId, entryId: entryId)),
      ),
    );

@immutable
class CoupleMapPeople {
  const CoupleMapPeople({
    this.selfUrl,
    required this.selfInitials,
    this.partnerUrl,
    required this.partnerInitials,
    required this.partnerName,
  });
  final String? selfUrl;
  final String selfInitials;
  final String? partnerUrl;
  final String partnerInitials;
  final String partnerName;
}

/// Names and avatars for the pins and the card. Never throws: a missing
/// profile shows initials.
final coupleMapPeopleProvider = FutureProvider.autoDispose
    .family<CoupleMapPeople, String>((ref, relationshipId) async {
      Future<T?> safe<T>(Future<T> f) async {
        try {
          return await f;
        } catch (_) {
          return null;
        }
      }

      final me = await safe(ref.watch(currentUserProfileProvider.future));
      final conversations =
          await safe(ref.watch(conversationsProvider.future)) ?? const [];
      final partnerConversation =
          conversations
              .where((c) => c.relationshipId == relationshipId)
              .firstOrNull;
      final partnerName =
          await safe(ref.watch(quiz.partnerNameProvider.future)) ??
          partnerConversation?.name;
      return CoupleMapPeople(
        selfUrl: me?.avatarUrl,
        selfInitials: initialsOf(me?.displayName ?? me?.username),
        partnerUrl: partnerConversation?.avatarUrl,
        partnerInitials: initialsOf(partnerName),
        partnerName: partnerName ?? 'your partner',
      );
    });
