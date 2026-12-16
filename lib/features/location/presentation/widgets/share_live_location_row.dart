import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/send_location_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Share live location" at the top of the location picker
/// (SendLocationSheet.leadingRows). The person picks 15 minutes, 1 hour or
/// 8 hours and taps Share; the share starts with a fresh precise fix and
/// the picker closes (SendLocationResult.liveShareStarted).
class ShareLiveLocationRow extends ConsumerStatefulWidget {
  const ShareLiveLocationRow({
    super.key,
    required this.relationshipId,
    required this.chatName,
  });

  final String relationshipId;

  /// Who sees it, for Android's notification while sharing.
  final String chatName;

  @override
  ConsumerState<ShareLiveLocationRow> createState() =>
      _ShareLiveLocationRowState();
}

class _ShareLiveLocationRowState extends ConsumerState<ShareLiveLocationRow> {
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    final gate = ref.read(liveShareFirstUseGateProvider);
    if (!await gate(context) || !mounted) return;
    final duration = await showLiveShareDurationSheet(context);
    if (duration == null || !mounted) return;

    setState(() => _busy = true);
    final outcome = await ref
        .read(liveLocationControllerProvider.notifier)
        .start(
          relationshipId: widget.relationshipId,
          duration: duration,
          chatName: widget.chatName,
          cancelled: () => !mounted,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case LiveStartOutcome.started:
        Navigator.of(
          context,
        ).pop(const SendLocationResult(liveShareStarted: true));
      case LiveStartOutcome.noAccess:
        _say(
          "Attune can't see where you are, so your live location can't be "
          'shared. To share it, allow location for Attune in Settings.',
        );
      case LiveStartOutcome.noFix:
        _say(
          "Your location couldn't be found just now, so nothing was shared. "
          'Try again in a moment.',
        );
      case LiveStartOutcome.failed:
        _say(
          "Your live location wasn't shared. Check your connection and try "
          'again.',
        );
      case LiveStartOutcome.cancelled:
        break;
    }
  }

  void _say(String text) {
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: InfoRowWidget(
      title: 'Share live location',
      subtitle:
          _busy
              ? 'Finding where you are'
              : 'Your partner sees where you are as you move, for as long '
                  'as you choose',
      icon: Icons.share_location_rounded,
      onTap: _busy ? null : () => unawaited(_share()),
      // An arrow: it leads to choosing how long (owner 2026-12-12).
      showTrailingArrow: true,
      titleMaxLines: 2,
      subTitleMaxLines: 3,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
    ),
  );
}

/// How long to share: 15 minutes, 1 hour or 8 hours, then Share. Null when
/// put away.
Future<LiveShareDuration?> showLiveShareDurationSheet(BuildContext context) =>
    showModalBottomSheet<LiveShareDuration>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const LiveShareDurationSheet(),
    );

class LiveShareDurationSheet extends StatefulWidget {
  const LiveShareDurationSheet({super.key});

  @override
  State<LiveShareDurationSheet> createState() => _LiveShareDurationSheetState();
}

class _LiveShareDurationSheetState extends State<LiveShareDurationSheet> {
  LiveShareDuration? _chosen;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final secondary = style?.copyWith(
      color: Theme.of(
        context,
      ).colorScheme.onSurface.withValues(alpha: OpacityTokens.secondaryText),
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.md,
          0,
          Spacing.md,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BottomSheetHeader(
              title: 'Share live location',
              actionLabel: 'Share',
              actionEnabled: _chosen != null,
              onPressed: () {
                final chosen = _chosen;
                if (chosen != null) Navigator.of(context).pop(chosen);
              },
            ),
            Text(
              'Your partner sees where you are in the chat, updating as you '
              'move, until the time you choose. You can stop sharing at any '
              'time.',
              style: style,
            ),
            const SizedBox(height: Spacing.md),
            for (final d in LiveShareDuration.values)
              AppChoiceCard(
                label: d.label,
                selected: _chosen == d,
                onTap: () => setState(() => _chosen = d),
              ),
            const SizedBox(height: Spacing.sm),
            Text(
              'Only your latest location is kept, and it is deleted when '
              'sharing stops. Sharing also stops if you turn location off '
              'or sign out.',
              style: secondary,
            ),
          ],
        ),
      ),
    );
  }
}
