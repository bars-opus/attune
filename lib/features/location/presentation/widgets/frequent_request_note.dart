import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/features/location/domain/location_request.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/location_request_providers.dart';
import 'package:attune/features/location/presentation/providers/location_safety_providers.dart';
import 'package:attune/features/location/presentation/widgets/location_first_use_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The private frequent-request note in the chat (send location phase 3):
/// "Being asked often where you are? You never have to share." with a link
/// to support. Only for the person asked 3 or more times in a day, decided
/// by a rule on the server that answers only about the caller, so the
/// person asking never knows it showed. Not a push, not a message. Put
/// away, it stays away for a day.
class FrequentLocationRequestNote extends ConsumerStatefulWidget {
  const FrequentLocationRequestNote({
    super.key,
    required this.relationshipId,
    required this.receivedCount,
  });

  final String relationshipId;

  /// How many requests from the partner the chat has loaded. A change (a
  /// new request arrived) asks the server again.
  final int receivedCount;

  @override
  ConsumerState<FrequentLocationRequestNote> createState() =>
      _FrequentLocationRequestNoteState();
}

class _FrequentLocationRequestNoteState
    extends ConsumerState<FrequentLocationRequestNote> {
  bool _hidden = false;

  @override
  void didUpdateWidget(covariant FrequentLocationRequestNote old) {
    super.didUpdateWidget(old);
    if (old.receivedCount != widget.receivedCount ||
        old.relationshipId != widget.relationshipId) {
      ref.invalidate(
        frequentLocationRequestNoteProvider(widget.relationshipId),
      );
    }
  }

  /// Put away: gone from this chat now, and for a day the next times it
  /// opens (the provider reads the time back).
  Future<void> _hide() async {
    setState(() => _hidden = true);
    try {
      await ref
          .read(locationSafetyNoteStoreProvider)
          .dismissFrequent(
            ref.read(locationNoteUserKeyProvider),
            widget.relationshipId,
            ref.read(liveLocationClockProvider)(),
          );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final show =
        !_hidden &&
        (ref
                .watch(
                  frequentLocationRequestNoteProvider(widget.relationshipId),
                )
                .valueOrNull ??
            false);
    final child =
        show
            ? _NoteCard(
              key: const ValueKey('frequent-request-note'),
              onSupport: () => LocationFirstUseNote.openSupport(context),
              onHide: () => unawaited(_hide()),
            )
            : const SizedBox.shrink(key: ValueKey('frequent-request-none'));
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

class _NoteCard extends StatelessWidget {
  const _NoteCard({super.key, required this.onSupport, required this.onHide});

  final VoidCallback onSupport;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.sm,
        Spacing.xs,
        Spacing.sm,
        Spacing.xs,
      ),
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md,
            Spacing.xs,
            Spacing.xs,
            Spacing.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.shield_outlined,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: Spacing.sm),
                      child: Text(
                        frequentRequestNoteText(AppLocalizations.of(context)!),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                        foregroundColor: scheme.primary,
                        alignment: Alignment.centerLeft,
                      ),
                      onPressed: onSupport,
                      child: Text(AppLocalizations.of(context)!.location_seeSupport),
                    ),
                  ],
                ),
              ),
              CircleIconButton(
                icon: Icons.close,
                size: 44,
                tooltip: AppLocalizations.of(context)!.location_dismissNote,
                onPressed: onHide,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
