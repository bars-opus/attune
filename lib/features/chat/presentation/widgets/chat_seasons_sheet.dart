import 'dart:async';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/settings/data/chat_seasons_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Seasonal patterns (owner 2026-12-09): which days change your chat's
/// pattern. Yours, on this phone; your partner keeps their own.
Future<void> showChatSeasonsSheet(BuildContext context) =>
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      widget: const ChatSeasonsSheet(),
    );

extension on ChatSeason {
  String get label => switch (this) {
    ChatSeason.newYear => 'New Year',
    ChatSeason.valentines => "Valentine's Day",
  };

  String get when => switch (this) {
    ChatSeason.newYear => '31 December to 2 January',
    ChatSeason.valentines => '14 February',
  };

  IconData get icon => switch (this) {
    ChatSeason.newYear => Icons.celebration_rounded,
    ChatSeason.valentines => Icons.local_florist_rounded,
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
          const BottomSheetHeader(title: 'Seasonal patterns'),
          InfoRowWidget(
            title: 'Anniversary and milestones',
            subtitle: 'Your anniversary, day 100, day 500, then every 1,000',
            icon: Icons.favorite_rounded,
            iconColor: Colors.grey,
            isToggleItem: true,
            showAvatar: false,
            showTrailingArrow: false,
            showDivider: true,
            toggleValue: choice.personal,
            onToggleChanged: (value) => unawaited(notifier.setPersonal(value)),
          ),
          for (final (i, season) in seasons.indexed)
            InfoRowWidget(
              title: season.label,
              subtitle: season.when,
              icon: season.icon,
              iconColor: Colors.grey,
              isToggleItem: true,
              showAvatar: false,
              showTrailingArrow: false,
              showDivider: i < seasons.length - 1,
              toggleValue: choice.seasons.contains(season),
              onToggleChanged:
                  (value) => unawaited(notifier.setSeason(season, value)),
            ),
          Padding(
            padding: EdgeInsets.all(Spacing.md.w),
            child: Text(
              'Only you see your choices. They stay on this phone.',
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
