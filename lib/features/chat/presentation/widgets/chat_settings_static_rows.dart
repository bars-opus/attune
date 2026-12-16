import 'dart:async';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/data/seen_receipts_repository.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/seen_receipts.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/settings/data/streak_replay_preference.dart';
import 'package:attune/features/chat/presentation/widgets/chat_background_sheet.dart';
import 'package:attune/features/chat/presentation/widgets/chat_seasons_sheet.dart';
import 'package:attune/features/couple_profile/presentation/about_us_entry.dart'
    show aboutUsLocation;
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/features/relationships/presentation/widgets/end_relationship_action.dart';

/// The three CardInkWell sections that used to sit in the (now deleted)
/// ChatSettingsScreen below its avatar/name identity card, and that now
/// render inside Pulse — Shared location/End relationship, Search/
/// Media/Starred, and Export/Import/Previous relationships. None of this
/// content depends on Conversation having resolved: every icon, title, and
/// subtitle is static, only each row's onTap closure needs the real
/// [conversation] (for navigation `extra` params). Extracted here so
/// PulseTab's _ChatSettingsTab wrapper can render this real content
/// immediately — before Conversation has loaded — while only the identity
/// card above it shows a loading skeleton, instead of blocking the WHOLE
/// page behind a spinner for data most of the page doesn't actually need.
///
/// [conversation] is null while still resolving: every row still renders
/// with its real icon/title/subtitle, but onTap is disabled (InfoRowWidget
/// shows its normal disabled-opacity treatment) rather than either
/// crashing on a null conversation or silently doing nothing with no
/// visual feedback.
class ChatSettingsStaticRows extends ConsumerWidget {
  const ChatSettingsStaticRows({super.key, required this.conversation});

  final Conversation? conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relationshipId = this.conversation?.relationshipId;
    // Defaults to false while loading: a privacy toggle must never show
    // "on" for a state it has not confirmed.
    final isSharingLocation =
        relationshipId == null
            ? false
            : ref
                    .watch(presenceStateProvider(relationshipId))
                    .valueOrNull
                    ?.isOn ??
                false;
    final historicalImportEnabled = ref.watch(
      chatHistoricalImportEnabledProvider,
    );
    final conversation = this.conversation;
    // About us, first (owner 2026-12-09): behind couple_profile like every
    // other About us entry, and only once the couple is known.
    final showAboutUs =
        relationshipId != null && ref.watch(coupleProfileEnabledProvider);

    final allowStreakReplays = ref.watch(streakReplayPreferenceProvider);
    // Off while loading or on error, like the location toggle above it.
    final seenReceipts =
        relationshipId == null
            ? SeenReceipts.off
            : ref.watch(seenReceiptsProvider(relationshipId)).valueOrNull ??
                SeenReceipts.off;

    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        children: [
          CardInkWell(
            child: Column(
              children: [
                if (showAboutUs)
                  InfoRowWidget(
                    key: const ValueKey('chat_details_about_us'),
                    title: AppLocalizations.of(context)!.aboutUs_title,
                    subtitle: AppLocalizations.of(context)!.chat_detailsAboutSubtitle,
                    icon: Icons.people_alt_outlined,
                    showAvatar: false,
                    showTrailingArrow: true,
                    showDivider: true,
                    iconColor: Colors.grey,
                    onTap: () => context.push(aboutUsLocation(relationshipId)),
                  ),
                // This toggle used to be hardcoded on and persist
                // nowhere -- the worst shape for a privacy control, since
                // it told every user their location was being shared when
                // nothing was. It is now the real switch.
                //
                // Turning it off DELETES the stored position rather than
                // hiding it, and the partner is not notified: an exit that
                // announces itself is not an exit.
                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_detailsShareLocation,
                  subtitle: AppLocalizations.of(context)!.chat_detailsShareLocationSubtitle,
                  icon: Icons.location_on_outlined,
                  isToggleItem: true,
                  showAvatar: false,
                  showTrailingArrow: false,
                  showDivider: true,
                  toggleValue: isSharingLocation,
                  iconColor: Colors.grey,
                  // InfoRowWidget requires a callback on toggle rows; with
                  // no couple yet there is nothing to share with.
                  onToggleChanged:
                      relationshipId == null
                          ? (_) {}
                          : (value) async {
                            final repository = ref.read(
                              presenceRepositoryProvider,
                            );
                            try {
                              if (value) {
                                await repository.startSharing(relationshipId);
                              } else {
                                await repository.stopSharing(relationshipId);
                              }
                            } catch (_) {
                              // Offline, or the couple has ended: say so —
                              // a silent failure here could leave someone
                              // believing they stopped sharing.
                              if (context.mounted) {
                                context.showErrorSnackbar(
                                  AppLocalizations.of(context)!.chat_detailsShareLocationFailed,
                                );
                              }
                            } finally {
                              // Re-read either way, so the switch shows the
                              // real state.
                              ref.invalidate(
                                coupleMapPresenceProvider(relationshipId),
                              );
                            }
                          },
                ),

                // One setting for chat read ticks and story seen marks
                // (Spec 1a). Shows my own vote; the subtitle says whether it
                // is on for both. Either partner's off is immediate and
                // silent; on needs both (SPEC §11 constraint 12).
                InfoRowWidget(
                  key: const ValueKey('seen_receipts_toggle'),
                  title: AppLocalizations.of(context)!.chat_seenReceiptsTitle,
                  subtitle:
                      seenReceipts.effective
                          ? AppLocalizations.of(context)!.chat_seenReceiptsOn
                          : seenReceipts.mine
                          ? AppLocalizations.of(context)!.chat_seenReceiptsMineOn
                          : AppLocalizations.of(context)!.chat_seenReceiptsOff,
                  icon: Icons.done_all_rounded,
                  isToggleItem: true,
                  showAvatar: false,
                  showTrailingArrow: false,
                  showDivider: true,
                  toggleValue: seenReceipts.mine,
                  iconColor: Colors.grey,
                  onToggleChanged:
                      relationshipId == null
                          ? (_) {}
                          : (value) async {
                            final repository = ref.read(
                              seenReceiptsRepositoryProvider,
                            );
                            try {
                              await repository.set(relationshipId, value);
                            } catch (_) {
                              if (context.mounted) {
                                context.showErrorSnackbar(
                                  AppLocalizations.of(context)!.chat_seenReceiptsFailure,
                                );
                              }
                            } finally {
                              ref.invalidate(
                                seenReceiptsProvider(relationshipId),
                              );
                            }
                          },
                ),

                // The same confirmation and ending as Settings → End
                // relationship (Spec 3a: no one is notified).
                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_detailsEnd,
                  subtitle:
                      AppLocalizations.of(context)!.chat_detailsEndSubtitle,
                  icon: Icons.heart_broken_outlined,
                  iconColor: Colors.grey,
                  showAvatar: false,
                  showTrailingArrow: true,
                  showDivider: false,
                  onTap:
                      relationshipId == null
                          ? null
                          : () => EndRelationshipAction.confirmAndEnd(
                            context,
                            relationshipId: relationshipId,
                          ),
                ),
              ],
            ),
          ),
          CardInkWell(
            child: Column(
              children: [
                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_detailsSearch,
                  subtitle: AppLocalizations.of(context)!.chat_detailsSearchSubtitle,
                  icon: Icons.search,
                  showTrailingArrow: true,
                  iconColor: Colors.grey,
                  showAvatar: false,
                  showDivider: true,
                  onTap:
                      conversation == null
                          ? null
                          : () async {
                            // Reached from Chat settings (not an already-open
                            // ChatScreen), so a tapped result pops this
                            // settings screen too and pushes a fresh
                            // ChatScreen with jumpTo — same shape as
                            // ChatMediaScreen's own "Go to message" handling
                            // below.
                            final jumpToId = await context.pushNamed<String>(
                              'chatMessageSearch',
                              extra: conversation,
                            );
                            if (jumpToId != null && context.mounted) {
                              context.pop();
                              context.pushNamed(
                                'chatScreen',
                                queryParameters: {'jumpTo': jumpToId},
                                extra: conversation,
                              );
                            }
                          },
                ),

                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_detailsMedia,
                  subtitle: AppLocalizations.of(context)!.chat_detailsMediaSubtitle,
                  icon: Icons.image_outlined,
                  showTrailingArrow: true,
                  iconColor: Colors.grey,
                  showAvatar: false,
                  showDivider: true,
                  onTap:
                      conversation == null
                          ? null
                          : () => context.pushNamed(
                            'chatMedia',
                            extra: conversation,
                          ),
                ),

                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_starredMessages,
                  subtitle: AppLocalizations.of(context)!.chat_detailsStarredSubtitle,
                  icon: Icons.star_border,
                  showAvatar: false,
                  showTrailingArrow: true,
                  iconColor: Colors.grey,
                  showDivider: false,
                  onTap:
                      conversation == null
                          ? null
                          : () => context.pushNamed(
                            'starredMessages',
                            extra: conversation,
                          ),
                ),
              ],
            ),
          ),
          CardInkWell(
            child: Column(
              children: [
                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_detailsExport,
                  iconColor: const Color.fromRGBO(158, 158, 158, 1),
                  subtitle: AppLocalizations.of(context)!.chat_detailsExportSubtitle,
                  icon: Icons.arrow_upward,
                  showAvatar: false,
                  showDivider: true,
                  onTap:
                      conversation == null
                          ? null
                          : historicalImportEnabled.valueOrNull == true
                          ? () => unawaited(
                            context.pushNamed(
                              'chatImport',
                              extra: conversation,
                            ),
                          )
                          : () {
                            context.showErrorSnackbar(
                              AppLocalizations.of(context)!.chat_detailsImportOff,
                            );
                          },
                ),

                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_importTitle,
                  iconColor: Colors.grey,
                  subtitle:
                      AppLocalizations.of(context)!.chat_detailsImportSubtitle,
                  icon: Icons.arrow_downward,
                  showAvatar: false,
                  showDivider: true,
                  onTap:
                      conversation == null
                          ? null
                          : historicalImportEnabled.valueOrNull == true
                          ? () => unawaited(
                            context.pushNamed(
                              'chatImport',
                              extra: conversation,
                            ),
                          )
                          : () {
                            context.showErrorSnackbar(
                              AppLocalizations.of(context)!.chat_detailsImportOff,
                            );
                          },
                ),

                // The pattern, plain or your own photo (owner
                // 2026-12-10): yours, on this phone; your partner keeps
                // their own.
                InfoRowWidget(
                  key: const ValueKey('chat_background_row'),
                  title: AppLocalizations.of(context)!.chat_detailsBackground,
                  subtitle: switch (chatBackgroundChoice(
                    ref,
                    highContrast: MediaQuery.highContrastOf(context),
                  )) {
                    ChatBackgroundChoice.pattern => AppLocalizations.of(context)!.chat_backgroundPattern,
                    ChatBackgroundChoice.plain => AppLocalizations.of(context)!.chat_backgroundPlain,
                    ChatBackgroundChoice.photo => AppLocalizations.of(context)!.chat_backgroundPhoto,
                  },
                  icon: Icons.wallpaper_rounded,
                  iconColor: Colors.grey,
                  showAvatar: false,
                  showTrailingArrow: true,
                  showDivider: true,
                  onTap: () => showChatBackgroundSheet(context),
                ),
                // Which days change the pattern (owner 2026-12-09): yours,
                // on this phone.
                InfoRowWidget(
                  key: const ValueKey('chat_seasons_row'),
                  title: AppLocalizations.of(context)!.chat_detailsSeasons,
                  subtitle: AppLocalizations.of(context)!.chat_detailsSeasonsSubtitle,
                  icon: Icons.celebration_rounded,
                  iconColor: Colors.grey,
                  showAvatar: false,
                  showTrailingArrow: true,
                  showDivider: true,
                  onTap: () => showChatSeasonsSheet(context),
                ),
                InfoRowWidget(
                  title: AppLocalizations.of(context)!.chat_previousRelationships,
                  showTrailingArrow: true,
                  subtitle: AppLocalizations.of(context)!.chat_detailsPreviousSubtitle,
                  icon: Icons.history,
                  iconColor: Colors.grey,
                  showAvatar: false,
                  showDivider: true,
                  onTap: () => context.pushNamed('previousRelationships'),
                ),
                if (conversation != null)
                  InfoRowWidget(
                    key: const ValueKey('streak_replays_toggle'),
                    title: AppLocalizations.of(context)!.chat_detailsReplays,
                    subtitle:
                        AppLocalizations.of(context)!.chat_detailsReplaysSubtitle,
                    icon: Icons.replay_rounded,
                    isToggleItem: true,
                    showAvatar: false,
                    showTrailingArrow: false,
                    showDivider: false,
                    toggleValue: allowStreakReplays,
                    iconColor: Colors.grey,
                    onToggleChanged:
                        (value) => unawaited(
                          ref
                              .read(streakReplayPreferenceProvider.notifier)
                              .setAllowReplays(value),
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
