// A photo that couldn't go up yet, held on the entry until it does or the
// writer lets it go (plan docs/superpowers/plans/2026-12-05-journal-offline-search.md,
// Task 9, audit M-4).
import 'dart:typed_data';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// "Photo not added yet", with Retry and Discard. Stays until one of them.
class JournalHeldPhoto extends StatelessWidget {
  const JournalHeldPhoto({
    super.key,
    required this.jpeg,
    required this.busy,
    required this.onRetry,
    required this.onDiscard,
  });

  final Uint8List jpeg;
  final bool busy;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.xs),
      padding: const EdgeInsets.fromLTRB(Spacing.sm, Spacing.sm, Spacing.sm, Spacing.xs),
      decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadiusTokens.mdAll),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadiusTokens.smAll,
            child: ExcludeSemantics(
              child: Image.memory(
                jpeg,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(Icons.photo_outlined, size: 40, color: scheme.outline),
              ),
            ),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(child: Text(AppLocalizations.of(context)!.reflectionJournal_photoNotAdded, style: text.bodyMedium)),
        ]),
        Wrap(alignment: WrapAlignment.end, spacing: Spacing.xs, children: [
          TextButton(onPressed: busy ? null : onDiscard, child: Text(AppLocalizations.of(context)!.reflectionJournal_discard)),
          TextButton(onPressed: busy ? null : onRetry, child: Text(AppLocalizations.of(context)!.reflectionJournal_retry)),
        ]),
      ]),
    );
  }
}
