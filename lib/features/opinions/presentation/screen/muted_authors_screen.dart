// lib/features/opinions/presentation/screen/muted_authors_screen.dart

import 'package:flutter/foundation.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/opinions/data/models/muted_author_model.dart';
import 'package:attune/features/opinions/presentation/providers/opinion_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The people this viewer has muted, newest mute first (§8.11 "Muting and
/// hiding") — the one place a mute can be undone.
///
/// Deliberately much plainer than an opinion list: a mute list is a short
/// list of opaque handles with nothing to expand into. There is no profile to
/// link to and no post to preview — anonymity means the handle IS the whole
/// identity available here (FORUM.md §3) — so each row is just the handle,
/// when it was muted, and an Unmute action.
///
/// A standalone pushed route with its own Scaffold + AppBar, so it
/// deliberately has NO SliverOverlapInjector: there is no enclosing
/// SliverOverlapAbsorber outside OpinionsTab's NestedScrollView to find.
class MutedAuthorsScreen extends ConsumerWidget {
  const MutedAuthorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mutedAsync = ref.watch(mutedAuthorsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.opinions_mutedTitle, style: TextStyle(fontSize: 18)),
        leading: AppIconButton(
          icon: Icons.arrow_back,
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        // The list only changes through mute/unmute (both of which invalidate
        // this provider), so pull-to-refresh is a convenience rather than the
        // primary path — but it costs one line and matches the other screens.
        onRefresh: () async => ref.invalidate(mutedAuthorsProvider),
        child: mutedAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) {
            // The real reason, in debug builds only (owner 2026-12-02, OK'd
            // for Opinions).
            if (kDebugMode) debugPrint('[settings] muted load failed: $error');
            return ErrorStateWidget.from(error);
          },
          data: (muted) => _buildList(context, ref, muted),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    List<MutedAuthor> muted,
  ) {
    if (muted.isEmpty) {
      // Always-scrollable so pull-to-refresh still works on an empty list —
      // same reason the feed screens use these physics.
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyStateWidget(
                icon: Icons.volume_off_outlined,
                title: AppLocalizations.of(context)!.opinions_noOneMuted,
                subtitle:
                    AppLocalizations.of(context)!.opinions_noOneMutedSub,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: muted.length,
      itemBuilder: (context, index) {
        final author = muted[index];
        return ListTile(
          title: Text(author.authorHandle),
          subtitle: Text(AppLocalizations.of(context)!.opinions_mutedWhen(_formatMutedAt(AppLocalizations.of(context)!, author.mutedAt))),
          trailing: TextButton(
            onPressed: () => _unmute(context, ref, author.authorHandle),
            child: Text(AppLocalizations.of(context)!.opinions_unmute),
          ),
        );
      },
    );
  }

  Future<void> _unmute(
    BuildContext context,
    WidgetRef ref,
    String authorHandle,
  ) async {
    try {
      await unmuteAuthor(ref, authorHandle: authorHandle);
      if (!context.mounted) return;
      context.showInfoSnackbar(AppLocalizations.of(context)!.opinions_unmuted);
    } catch (_) {
      if (!context.mounted) return;
      context.showInfoSnackbar(AppLocalizations.of(context)!.opinions_unmuteFailed);
    }
  }

  /// Same relative-time shape OpinionCard uses for post timestamps, so a mute
  /// date reads the same way a post date does elsewhere in this feature.
  String _formatMutedAt(AppLocalizations l, DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 7) return l.opinions_agoWeeks((diff.inDays / 7).floor());
    if (diff.inDays > 0) return l.opinions_agoDays(diff.inDays);
    if (diff.inHours > 0) return l.opinions_agoHours(diff.inHours);
    if (diff.inMinutes > 0) return l.opinions_agoMinutes(diff.inMinutes);
    return l.opinions_justNow;
  }
}
