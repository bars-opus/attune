import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_text_button.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/place_map_links.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/place_update_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A live share in the chat, for both people: "Kofi is sharing live
/// location · until 09:40 AM" over a map picture of the latest point that
/// updates as they move, and "Live location ended" once it is over (no
/// picture: the point is gone). The sender's own card has Stop. Under the
/// title, "Updated N minutes ago" (refreshing), and on the partner's card a
/// plain warning once no point has come for [liveStaleAfter].
class LiveLocationMessageBubble extends ConsumerStatefulWidget {
  const LiveLocationMessageBubble({
    super.key,
    required this.messageId,
    required this.relationshipId,
    required this.isMine,
    required this.senderName,
    this.foregroundColor,
  });

  final String messageId;
  final String relationshipId;
  final bool isMine;

  /// The partner's name, for their card ("Kofi is sharing…").
  final String senderName;
  final Color? foregroundColor;

  @override
  ConsumerState<LiveLocationMessageBubble> createState() =>
      _LiveLocationMessageBubbleState();
}

class _LiveLocationMessageBubbleState
    extends ConsumerState<LiveLocationMessageBubble> {
  Timer? _tick;
  Timer? _fresh;
  bool _stopping = false;

  @override
  void initState() {
    super.initState();
    // "Updated N minutes ago" keeps counting while the card is on screen.
    _fresh = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _fresh?.cancel();
    super.dispose();
  }

  /// Turns the card to "ended" at the end time, without waiting for the
  /// server.
  void _rebuildAt(DateTime endsAt, DateTime now) {
    _tick?.cancel();
    final left = endsAt.difference(now);
    if (left.isNegative) return;
    _tick = Timer(left + const Duration(milliseconds: 50), () {
      if (mounted) setState(() {});
    });
  }

  ({String messageId, String relationshipId}) get _key => (
    messageId: widget.messageId,
    relationshipId: widget.relationshipId,
  );

  Future<void> _stop(LiveLocationShare share) async {
    if (_stopping) return;
    setState(() => _stopping = true);
    var stopped = true;
    if (ref.read(liveLocationControllerProvider)?.shareId == share.shareId) {
      stopped = await ref.read(liveLocationControllerProvider.notifier).stop();
    } else {
      try {
        await ref.read(liveLocationRepositoryProvider).stop(share.shareId);
      } catch (_) {
        stopped = false;
      }
    }
    if (!mounted) return;
    if (!stopped) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(liveStopFailedSentence(AppLocalizations.of(context)!, share.endsAt))),
      );
    }
    ref.invalidate(liveLocationShareProvider(_key));
    setState(() => _stopping = false);
  }

  Future<void> _open(LiveLocationShare share, String label) async {
    final uri = placeMapsUri(
      latitude: share.latitude!,
      longitude: share.longitude!,
      label: label,
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final share = ref.watch(liveLocationShareProvider(_key)).valueOrNull;
    final now = ref.watch(liveLocationClockProvider)();
    final textTheme = Theme.of(context).textTheme;
    final colour =
        widget.foregroundColor ?? Theme.of(context).colorScheme.onSurface;

    final live = share != null && share.isLiveAt(now);
    final ended = share != null && !live;
    if (live) _rebuildAt(share.endsAt, now);

    final String title;
    if (live) {
      final until = liveUntilTime(share.endsAt);
      title =
          widget.isMine
              ? AppLocalizations.of(context)!.location_bubbleMineUntil(until)
              : AppLocalizations.of(context)!.location_bubbleTheirsUntil(widget.senderName, until);
    } else if (ended) {
      title = AppLocalizations.of(context)!.location_bubbleEnded;
    } else {
      title = AppLocalizations.of(context)!.location_bubbleTitle;
    }

    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            ended ? Icons.location_off_outlined : Icons.share_location_rounded,
            size: 20,
            color: colour,
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Flexible(
          child: Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              color: colour,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    final showMap = live && share.hasPoint;
    // Final review I-2: how fresh the point is, and, after a long silence,
    // a plain warning on the partner's card (a still phone keeps sending
    // keep-alive points, so silence means the phone stopped).
    final pointAt = live ? share.pointAt : null;
    final updated = pointAt == null ? null : liveUpdatedSentence(AppLocalizations.of(context)!, pointAt, now);
    final stale = pointAt != null && liveIsStale(pointAt, now);
    final secondary = textTheme.bodySmall?.copyWith(
      color: colour.withValues(alpha: 0.8),
    );
    final mapLabel =
        widget.isMine
            ? AppLocalizations.of(context)!.location_bubbleMapMine
            : AppLocalizations.of(context)!.location_bubbleMapTheirs(widget.senderName);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showMap) ...[
          Semantics(
            button: true,
            label: AppLocalizations.of(context)!.location_mapOf(mapLabel),
            hint: AppLocalizations.of(context)!.location_opensInMaps,
            excludeSemantics: true,
            onTap: () => unawaited(_open(share, mapLabel)),
            child: InkWell(
              onTap: () => unawaited(_open(share, mapLabel)),
              borderRadius: BorderRadius.circular(BorderRadiusTokens.md),
              child: Opacity(
                opacity: stale ? 0.5 : 1,
                child: PlaceStaticMap(
                  latitude: share.latitude!,
                  longitude: share.longitude!,
                  live: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.sm),
        ],
        heading,
        if (updated != null) ...[
          const SizedBox(height: Spacing.xs),
          Text(updated, style: secondary),
        ],
        if (stale && !widget.isMine) ...[
          const SizedBox(height: Spacing.xs),
          Text(
            AppLocalizations.of(context)!.location_bubbleStale(widget.senderName),
            style: secondary,
          ),
        ],
        if (live && widget.isMine)
          AppTextButton(
            text: AppLocalizations.of(context)!.location_stopSharing,
            alignment: Alignment.centerLeft,
            minimumSize: const Size(44, 44),
            textColor: colour,
            onPressed: _stopping ? null : () => unawaited(_stop(share)),
          ),
      ],
    );
  }
}
