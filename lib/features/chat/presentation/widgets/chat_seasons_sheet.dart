import 'dart:async';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/widgets/chat_background_sheet.dart';
import 'package:attune/features/settings/data/chat_background_photo.dart';
import 'package:attune/features/settings/data/chat_seasons_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Seasonal patterns (owner 2026-12-09): which days change your chat's
/// pattern. Yours, on this phone; your partner keeps their own.
Future<void> showChatSeasonsSheet(BuildContext context) =>
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      // As Chat background: the rows reach close to the edges.
      padding: Spacing.sm,
      widget: const ChatSeasonsSheet(),
    );

extension on ChatSeason {
  String label(AppLocalizations l) => switch (this) {
    ChatSeason.newYear => l.chat_seasonNewYear,
    ChatSeason.valentines => l.chat_seasonValentines,
    ChatSeason.christmas => l.chat_seasonChristmas,
    ChatSeason.easter => l.chat_seasonEaster,
    ChatSeason.ramadan => l.chat_seasonRamadan,
    ChatSeason.eidAlFitr => l.chat_seasonEidAlFitr,
    ChatSeason.eidAlAdha => l.chat_seasonEidAlAdha,
  };

  String when(AppLocalizations l) => switch (this) {
    ChatSeason.newYear => l.chat_seasonNewYearWhen,
    ChatSeason.valentines => l.chat_seasonValentinesWhen,
    ChatSeason.christmas => l.chat_seasonChristmasWhen,
    ChatSeason.easter => l.chat_seasonEasterWhen,
    ChatSeason.ramadan => l.chat_seasonRamadanWhen,
    ChatSeason.eidAlFitr => l.chat_seasonEidAlFitrWhen,
    ChatSeason.eidAlAdha => l.chat_seasonEidAlAdhaWhen,
  };

  IconData get icon => switch (this) {
    ChatSeason.newYear => Icons.celebration_rounded,
    ChatSeason.valentines => Icons.local_florist_rounded,
    ChatSeason.christmas => Icons.park_rounded,
    ChatSeason.easter => Icons.egg_rounded,
    ChatSeason.ramadan => Icons.nightlight_round,
    ChatSeason.eidAlFitr || ChatSeason.eidAlAdha => Icons.auto_awesome_rounded,
  };
}

class ChatSeasonsSheet extends ConsumerWidget {
  const ChatSeasonsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(chatSeasonsPreferenceProvider);
    final notifier = ref.read(chatSeasonsPreferenceProvider.notifier);
    final seasons = ChatSeason.values.where((s) => s.reviewed).toList();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          // No title (owner 2026-12-10): the row that opens it says it.
          const BottomSheetHeader(title: ''),
          // Your own photo replaces the patterns (owner 2026-12-10); the
          // day's greeting still shows.
          // With the pattern over the photo, the day patterns show there.
          if (ref.watch(chatBackgroundPhotoProvider) case final photo?
              when !photo.showPattern)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Spacing.md.w,
                vertical: Spacing.sm,
              ),
              child: Text(
                AppLocalizations.of(context)!.chat_seasonsPhotoNote,
                key: const ValueKey('chat_seasons_photo_note'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          // One card, like Chat background (owner 2026-12-10).
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.xs.w),
            child: CardInkWell(
              key: const ValueKey('chat_seasons_card'),
              child: Column(
                children: [
                  InfoRowWidget(
                    title: AppLocalizations.of(context)!.chat_seasonsAnniversary,
                    subtitle:
                        AppLocalizations.of(context)!.chat_seasonsAnniversarySubtitle,
                    icon: Icons.favorite_rounded,
                    iconColor: Colors.grey,
                    isToggleItem: true,
                    showAvatar: false,
                    showTrailingArrow: false,
                    showDivider: true,
                    toggleValue: choice.personal,
                    onToggleChanged: (value) => unawaited(notifier.setPersonal(value)),
                    // Your own days previewed too (owner 2026-12-10).
                    bottomWidget: Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: Spacing.md,
                        children: [
                          for (final (key, label, pattern, greeting) in [
                            (
                              'anniversary',
                              AppLocalizations.of(context)!.chat_previewAnniversary,
                              ChatPatternKey.anniversary,
                              AppLocalizations.of(context)!.chat_previewAnniversaryGreeting,
                            ),
                            (
                              'milestone',
                              AppLocalizations.of(context)!.chat_previewMilestone,
                              ChatPatternKey.milestone,
                              AppLocalizations.of(context)!.chat_previewMilestoneGreeting,
                            ),
                            (
                              'birthday',
                              AppLocalizations.of(context)!.chat_previewBirthday,
                              ChatPatternKey.birthday,
                              AppLocalizations.of(context)!.chat_previewBirthdayGreeting,
                            ),
                          ])
                            IntrinsicWidth(
                              child: AppButton(
                                key: ValueKey('chat_season_preview_$key'),
                                label: label,
                                variant: ButtonVariant.text,
                                padding: EdgeInsets.zero,
                                onPressed:
                                    () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder:
                                            (_) => ChatSeasonPreviewScreen.personal(
                                              pattern: pattern,
                                              greeting: greeting,
                                            ),
                                      ),
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  for (final (i, season) in seasons.indexed)
                    InfoRowWidget(
                      title: season.label(AppLocalizations.of(context)!),
                      subtitle: season.when(AppLocalizations.of(context)!),
                      icon: season.icon,
                      iconColor: Colors.grey,
                      isToggleItem: true,
                      showAvatar: false,
                      showTrailingArrow: false,
                      showDivider: i < seasons.length - 1,
                      toggleValue: choice.seasons.contains(season),
                      onToggleChanged:
                          (value) => unawaited(notifier.setSeason(season, value)),
                      // See it on your own background first (owner
                      // 2026-12-10), whether it's on or off.
                      // Text only, starting under the title (owner
                      // 2026-12-10): sized to its label, no inset.
                      bottomWidget: Align(
                        alignment: Alignment.centerLeft,
                        child: IntrinsicWidth(
                          child: AppButton(
                          key: ValueKey('chat_season_preview_${season.name}'),
                          label: AppLocalizations.of(context)!.chat_preview,
                          variant: ButtonVariant.text,
                          padding: EdgeInsets.zero,
                          onPressed:
                              () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder:
                                      (_) =>
                                          ChatSeasonPreviewScreen(season: season),
                                ),
                              ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Spacing.xs.w,
              vertical: Spacing.sm,
            ),
            child: Text(
              AppLocalizations.of(context)!.chat_seasonsFooter,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
