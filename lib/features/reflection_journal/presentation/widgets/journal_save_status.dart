// "Not saved yet" / "Saved" beside an open journal entry (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 9).
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/journal_sync.dart';

/// Writing of [entryId] still on this phone: a cloud-off icon and "Not
/// saved yet". Once this visit's writing has reached the server: "Saved".
/// Otherwise nothing. A save that lands within [settle] never shows "Not
/// saved yet" (no flicker on every save with a signal). It grows at large text.
class JournalSaveStatus extends ConsumerStatefulWidget {
  const JournalSaveStatus({super.key, required this.entryId});
  final String entryId;

  static const settle = Duration(milliseconds: 800);

  @override
  ConsumerState<JournalSaveStatus> createState() => _JournalSaveStatusState();
}

enum _Shown { none, pending, saved }

class _JournalSaveStatusState extends ConsumerState<JournalSaveStatus> {
  _Shown _shown = _Shown.none;
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    ref.listenManual<bool>(
      journalPendingEntriesProvider.select((p) => p.contains(widget.entryId)),
      (_, pending) => _onPending(pending),
      fireImmediately: true,
    );
  }

  void _onPending(bool pending) {
    if (pending) {
      if (_shown == _Shown.pending || _wait != null) return;
      _wait = Timer(JournalSaveStatus.settle, () {
        _wait = null;
        if (mounted) setState(() => _shown = _Shown.pending);
      });
      return;
    }
    final waited = _wait != null;
    _wait?.cancel();
    _wait = null;
    // Landed: "Saved" once something was waiting this visit.
    if (_shown == _Shown.pending || waited) {
      if (mounted) setState(() => _shown = _Shown.saved);
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant);
    final loc = AppLocalizations.of(context)!;
    final Widget child = switch (_shown) {
      _Shown.none => const SizedBox.shrink(key: ValueKey('none')),
      _Shown.pending => Row(
          key: const ValueKey('pending'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 16, color: scheme.onSurfaceVariant),
            const SizedBox(width: Spacing.xs),
            Flexible(child: Text(loc.reflectionJournal_notSavedYet, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      _Shown.saved => Text(loc.reflectionJournal_saved, key: const ValueKey('saved'), style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      // Grows with the phone's text size (never scaled back down), and
      // ends in "…" where the bar runs out (final review M10).
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
        layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, if (current != null) current]),
        child: child,
      ),
    );
  }
}
