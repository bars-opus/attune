import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_text_button.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The sender's banner in the chat while they share their live location:
/// "You're sharing your location until 09:40 AM" with Stop. Only the person
/// sharing sees it, and only in the chat they share with.
///
/// After the app was closed and opened again, the server still knows the
/// share: the banner shows it from there, and a share this phone started
/// carries on following the phone (LiveLocationController.resume).
class LiveLocationBanner extends ConsumerStatefulWidget {
  const LiveLocationBanner({
    super.key,
    required this.relationshipId,
    required this.chatName,
  });

  final String relationshipId;

  /// Who sees it, for Android's notification when a share resumes.
  final String chatName;

  @override
  ConsumerState<LiveLocationBanner> createState() => _LiveLocationBannerState();
}

class _LiveLocationBannerState extends ConsumerState<LiveLocationBanner> {
  Timer? _tick;
  bool _stopping = false;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  /// Rebuilds at the end time, so the banner goes even if nothing else
  /// changes.
  void _rebuildAt(DateTime endsAt, DateTime now) {
    _tick?.cancel();
    final left = endsAt.difference(now);
    if (left.isNegative) return;
    _tick = Timer(left + const Duration(milliseconds: 50), () {
      if (mounted) setState(() {});
    });
  }

  Future<void> _stop(String shareId, DateTime endsAt) async {
    if (_stopping) return;
    setState(() => _stopping = true);
    final controller = ref.read(liveLocationControllerProvider.notifier);
    var stopped = true;
    if (ref.read(liveLocationControllerProvider)?.shareId == shareId) {
      stopped = await controller.stop();
    } else {
      // Live from before a restart or from another phone of mine.
      try {
        await ref.read(liveLocationRepositoryProvider).stop(shareId);
      } catch (_) {
        stopped = false;
      }
    }
    ref.invalidate(myLiveShareProvider(widget.relationshipId));
    if (!mounted) return;
    setState(() => _stopping = false);
    // Final review I-3: never a silent failure. This phone has stopped; the
    // server is told when back online (the stop is owed).
    if (!stopped) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(liveStopFailedSentence(AppLocalizations.of(context)!, endsAt))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(liveLocationClockProvider)();
    final session = ref.watch(liveLocationControllerProvider);
    final server = ref.watch(myLiveShareProvider(widget.relationshipId));

    String? shareId;
    DateTime? endsAt;
    if (session != null &&
        session.relationshipId == widget.relationshipId &&
        session.endsAt.isAfter(now)) {
      shareId = session.shareId;
      endsAt = session.endsAt;
    } else {
      final share = server.valueOrNull;
      if (share != null && share.isLiveAt(now)) {
        shareId = share.shareId;
        endsAt = share.endsAt;
        // Started on this phone before the app was closed: follow again.
        if (session == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            unawaited(
              ref
                  .read(liveLocationControllerProvider.notifier)
                  .resume(share, chatName: widget.chatName),
            );
          });
        }
      }
    }

    Widget child = const SizedBox.shrink(key: ValueKey('live-banner-none'));
    if (shareId != null && endsAt != null) {
      _rebuildAt(endsAt, now);
      child = _BannerCard(
        key: const ValueKey('live-banner'),
        text: AppLocalizations.of(context)!.location_bannerSharing(liveUntilTime(endsAt)),
        stopping: _stopping,
        onStop: () => unawaited(_stop(shareId!, endsAt!)),
      );
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: child,
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    super.key,
    required this.text,
    required this.stopping,
    required this.onStop,
  });

  final String text;
  final bool stopping;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.sm,
        Spacing.xs,
        Spacing.sm,
        Spacing.xs,
      ),
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md,
            Spacing.xs,
            Spacing.xs,
            Spacing.xs,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.share_location_rounded,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              AppTextButton(
                text: AppLocalizations.of(context)!.location_stop,
                alignment: Alignment.center,
                minimumSize: const Size(44, 44),
                textColor: scheme.onPrimaryContainer,
                onPressed: stopping ? null : onStop,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
