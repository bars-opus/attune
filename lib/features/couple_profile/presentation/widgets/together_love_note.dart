// Under the seconds on Our time together (owner 2026-12-08): About us's own
// line for how far they've come (it grows with the years), then a short
// romantic message, a different one each day. Warm, never a judgement, and
// nothing while celebrations are paused (as About us).
import 'package:attune/features/couple_profile/presentation/about_us_copy.dart'
    show timeTogetherCheer;
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The day's message: one a day, in turn.
const List<String> togetherLoveNotes = [
  'Every day you chose each other is in these numbers.',
  "The small moments add up to something big. Here's yours.",
  'Every second here is one you spent side by side.',
  "You've built something only the two of you know.",
  "Here's to the ordinary days that made you two.",
  'Love grows in the little things you do for each other.',
  'Every laugh, every hard day, every hello: all of it counts.',
  "Time together is the best gift you've given each other.",
  'Keep choosing each other, one day at a time.',
  'Your story is still being written, one second at a time.',
  'What you share took time. It shows.',
  "Love isn't counted in days, but every one of these mattered.",
];

/// The message for [day] (days together): the next one each day.
String togetherLoveNote(int day) =>
    togetherLoveNotes[day % togetherLoveNotes.length];

// The sheet's ink on the white sheet; in dark mode the sheet is dark and
// the ink comes from the theme (owner 2026-12-17).
const Color _title = Color(0xFF1C1C1E);
const Color _body = Color(0xFF6E6E73);

class TogetherLoveNote extends ConsumerWidget {
  const TogetherLoveNote({
    super.key,
    required this.since,
    required this.today,
    required this.days,
  });

  final DateTime since;
  final DateTime today;
  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isQuietProvider)) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      key: const ValueKey('together-love-note'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 8),
      child: Column(
        children: [
          Text(
            timeTogetherCheer(loc, since, today),
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(
              color: dark ? theme.colorScheme.onSurface : _title,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            togetherLoveNote(days),
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(
              color: dark ? theme.colorScheme.onSurfaceVariant : _body,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
