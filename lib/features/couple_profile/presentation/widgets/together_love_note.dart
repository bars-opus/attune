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

/// The day's messages: one a day, in turn.
List<String> togetherLoveNotes(AppLocalizations loc) => [
  loc.coupleProfile_loveNote1,
  loc.coupleProfile_loveNote2,
  loc.coupleProfile_loveNote3,
  loc.coupleProfile_loveNote4,
  loc.coupleProfile_loveNote5,
  loc.coupleProfile_loveNote6,
  loc.coupleProfile_loveNote7,
  loc.coupleProfile_loveNote8,
  loc.coupleProfile_loveNote9,
  loc.coupleProfile_loveNote10,
  loc.coupleProfile_loveNote11,
  loc.coupleProfile_loveNote12,
];

/// The message for [day] (days together): the next one each day.
String togetherLoveNote(AppLocalizations loc, int day) {
  final notes = togetherLoveNotes(loc);
  return notes[day % notes.length];
}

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
            togetherLoveNote(loc, days),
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
