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
import 'package:attune/i10n/generated/app_localizations.dart';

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
          AppLocalizations.of(context)!.location_liveNoAccess,
        );
      case LiveStartOutcome.noFix:
        _say(
          AppLocalizations.of(context)!.location_liveNoFix,
        );
      case LiveStartOutcome.failed:
        _say(
          AppLocalizations.of(context)!.location_liveFailed,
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
      title: AppLocalizations.of(context)!.location_shareLive,
      subtitle:
          _busy
              ? AppLocalizations.of(context)!.location_finding
              : AppLocalizations.of(context)!.location_shareLiveSub,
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
              title: AppLocalizations.of(context)!.location_shareLive,
              actionLabel: AppLocalizations.of(context)!.location_share,
              actionEnabled: _chosen != null,
              onPressed: () {
                final chosen = _chosen;
                if (chosen != null) Navigator.of(context).pop(chosen);
              },
            ),
            Text(
              AppLocalizations.of(context)!.location_liveExplainOne,
              style: style,
            ),
            const SizedBox(height: Spacing.md),
            for (final d in LiveShareDuration.values)
              AppChoiceCard(
                label: d.label(AppLocalizations.of(context)!),
                selected: _chosen == d,
                onTap: () => setState(() => _chosen = d),
              ),
            const SizedBox(height: Spacing.sm),
            Text(
              AppLocalizations.of(context)!.location_liveExplainTwo,
              style: secondary,
            ),
          ],
        ),
      ),
    );
  }
}
