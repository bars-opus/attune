import 'package:attune/app/theme/design_tokens.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

enum ConflictChoice { keepMine, useTheirs, copyMine }

/// Spec §4 "Conflicts": the second save never silently overwrites.
Future<ConflictChoice?> showConflictSheet(
  BuildContext context, {
  required String theirs,
  String? title,
  String? mine,
  bool offerCopy = true,
}) =>
    showModalBottomSheet<ConflictChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) {
        final l = AppLocalizations.of(c)!;
        return SafeArea(
        child: Padding(
          padding: Spacing.pagePadding,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title ?? l.planning_conflictTitle, style: Theme.of(c).textTheme.titleLarge),
            const Gap(Spacing.sm),
            Text(l.planning_conflictTheirVersion, style: Theme.of(c).textTheme.labelLarge),
            const Gap(Spacing.xs),
            Container(
              padding: Spacing.allSm,
              decoration: BoxDecoration(
                color: Theme.of(c).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadiusTokens.smAll,
              ),
              child: Text(theirs.isEmpty ? l.planning_conflictEmpty : theirs, maxLines: 8, overflow: TextOverflow.ellipsis),
            ),
            // An offline item edit shows both (Round 1).
            if (mine != null) ...[
              const Gap(Spacing.sm),
              Text(l.planning_conflictYourVersion, style: Theme.of(c).textTheme.labelLarge),
              const Gap(Spacing.xs),
              Container(
                padding: Spacing.allSm,
                decoration: BoxDecoration(
                  color: Theme.of(c).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadiusTokens.smAll,
                ),
                child: Text(mine.isEmpty ? l.planning_conflictEmpty : mine, maxLines: 8, overflow: TextOverflow.ellipsis),
              ),
            ],
            const Gap(Spacing.lg),
            AppButton(label: l.planning_conflictKeepMine, onPressed: () => Navigator.pop(c, ConflictChoice.keepMine)),
            const Gap(Spacing.sm),
            AppButton(
              label: l.planning_conflictUseTheirs,
              variant: ButtonVariant.outline,
              onPressed: () => Navigator.pop(c, ConflictChoice.useTheirs),
            ),
            if (offerCopy) const Gap(Spacing.sm),
            if (offerCopy) AppButton(
              label: l.planning_conflictCopyMine,
              variant: ButtonVariant.text,
              onPressed: () => Navigator.pop(c, ConflictChoice.copyMine),
            ),
          ]),
        ),
      );
      },
    );
