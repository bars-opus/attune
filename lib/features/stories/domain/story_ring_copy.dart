/// Screen-reader labels and short copy for the story rings (03 L2). The
/// words live in the l10n files; this keeps the choosing in one place.
library;

import 'package:attune/i10n/generated/app_localizations.dart';

/// The `+` (camera) on my ring.
String storyRingAddLabel(AppLocalizations l) => l.stories_ringAdd;

/// My ring with posted stories: "Your story, 3 items".
String storyRingMineLabel(AppLocalizations l, int active) =>
    l.stories_ringMine(active);

/// My ring while a story posts: "Your story, posting, 2 posted".
String storyRingPostingLabel(AppLocalizations l, int posted) =>
    posted > 0 ? l.stories_ringPostingCount(posted) : l.stories_ringPosting;

/// The partner's ring: "Ama's story, 2 new of 5", or, all seen,
/// "Ama's story, 5 items, all seen".
String storyRingPartnerLabel(
  AppLocalizations l,
  String name, {
  required int active,
  required int unviewed,
}) {
  final fresh = unviewed.clamp(0, active);
  return fresh == 0
      ? l.stories_ringPartnerAllSeen(name, active)
      : l.stories_ringPartnerNew(name, fresh, active);
}

/// A calendar day's ring: "Your stories from this day, 2 items".
String storyDayRingLabel(
  AppLocalizations l, {
  required bool mine,
  required int count,
  String? partnerName,
}) {
  if (mine) return l.stories_dayRingMine(count);
  return partnerName == null
      ? l.stories_dayRingPartnerUnknown(count)
      : l.stories_dayRingPartner(partnerName, count);
}

/// Under the rings when a read failed (03 M3).
({String title, String line}) storyRingsLoadErrorCopy(
  AppLocalizations l, {
  required bool showingLastKnown,
  required bool online,
}) => (
  title:
      !online
          ? l.stories_ringsOffline
          : showingLastKnown
          ? l.stories_ringsRefreshFailed
          : l.stories_ringsLoadFailed,
  line:
      showingLastKnown
          ? l.stories_ringsShowingLast
          : online
          ? l.stories_ringsTryAgain
          : l.stories_ringsLoadOnline,
);

/// A ring whose only story is still posting (03 L1).
String storyRingStillPostingCopy(AppLocalizations l) => l.stories_stillPosting;

/// Stories queued for a relationship that is not the one shown (03 M6).
String storyOrphanedPostsCopy(AppLocalizations l, int count) =>
    l.stories_orphaned(count);
