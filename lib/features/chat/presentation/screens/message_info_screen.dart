// lib/features/chat/presentation/screens/message_info_screen.dart
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/widgets/message_bubble.dart';

/// Read-only detail view for a single message: a live preview of the
/// bubble, then every timestamp the app actually has for it — sent,
/// delivered, read, edited, viewed-once — each only when it applies to
/// this message's type and status, never a placeholder row for something
/// that never happened.
///
/// Opened from the focused-menu "Info" action. Deliberately takes the
/// [Message] itself rather than an id + a provider lookup: this is a
/// point-in-time snapshot of what the menu was already showing, the same
/// way [MessageActionsSheet]'s own timestamp header works, so info stays
/// consistent with whatever the user just long-pressed even if the
/// message updates (a read receipt landing) the instant after they tap.
class MessageInfoScreen extends StatelessWidget {
  const MessageInfoScreen({super.key, required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final rows = _buildRows(context);

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(AppLocalizations.of(context)!.chat_messageInfo, style: textTheme.titleMedium),
        leading: CircleBackButton(
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The real bubble, not a mock-up of one — MessageBubble with
            // no currentUserId disables its own long-press (canOpenActions
            // reads currentUserId != null), so this can never recursively
            // open the menu that led here.
            Align(
              alignment:
                  message.isMine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.78,
                ),
                child: MessageBubble(message: message),
              ),
            ),
            Gap(Spacing.lg),
            if (rows.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: Spacing.md),
                child: Text(
                  AppLocalizations.of(context)!.chat_messageInfoNone,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  ),
                  borderRadius: BorderRadius.circular(BorderRadiusTokens.lg),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      rows[i],
                      if (i != rows.length - 1) const AppDivider(),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// One row per timestamp that actually exists and is meaningful for
  /// this message — never a row reading "—" for something that never
  /// happened. Ordered as the events happened: sent first, deleted last
  /// (nothing meaningful can follow a deletion).
  List<Widget> _buildRows(BuildContext context) {
    final rows = <Widget>[];

    // Deleted messages carry no further useful timeline — the tombstone
    // already says who deleted it and there is nothing else to show.
    if (message.isDeleted) {
      rows.add(
        _InfoRow(
          icon: Icons.block_outlined,
          title: message.isMine ? AppLocalizations.of(context)!.chat_youDeletedMessage : AppLocalizations.of(context)!.chat_infoDeleted,
          subtitle:
              message.deletedAt != null
                  ? _formatFull(context, message.deletedAt!)
                  : null,
        ),
      );
      return rows;
    }

    rows.add(
      _InfoRow(
        icon: Icons.schedule_rounded,
        title: AppLocalizations.of(context)!.chat_infoSent,
        subtitle: _formatFull(context, message.createdAt),
      ),
    );

    if (message.editedAt != null) {
      rows.add(
        _InfoRow(
          icon: Icons.edit_outlined,
          title: AppLocalizations.of(context)!.chat_infoEdited,
          subtitle: _formatFull(context, message.editedAt!),
        ),
      );
    }

    // Delivered/read only mean something for a message the viewer SENT —
    // there is no "delivered to you" concept for your own inbox, and this
    // app never tracked it for the other direction.
    // A location request shows neither (send location phase 3): not
    // answering looks the same as not seeing it.
    if (message.isMine && !message.isLocationRequest) {
      if (message.deliveredAt != null) {
        rows.add(
          _InfoRow(
            icon: Icons.done_all_rounded,
            title: AppLocalizations.of(context)!.chat_infoDelivered,
            subtitle: _formatFull(context, message.deliveredAt!),
          ),
        );
      }
      if (message.readAt != null) {
        rows.add(
          _InfoRow(
            icon: Icons.done_all_rounded,
            iconColor: Theme.of(context).colorScheme.primary,
            title: AppLocalizations.of(context)!.chat_infoRead,
            subtitle: _formatFull(context, message.readAt!),
          ),
        );
      } else if (message.status == MessageStatus.failed) {
        rows.add(
          _InfoRow(
            icon: Icons.error_outline_rounded,
            iconColor: Theme.of(context).colorScheme.error,
            title: AppLocalizations.of(context)!.chat_infoFailed,
          ),
        );
      }
    }

    // View-once media (streaks, ephemeral video): when the RECIPIENT
    // opened it, distinct from an ordinary "read" receipt — message.dart
    // tracks the two separately (viewedAt vs readAt) because a view-once
    // open also starts the countdown to the media being destroyed.
    if (message.viewedAt != null) {
      rows.add(
        _InfoRow(
          icon: Icons.visibility_outlined,
          title: message.isMine ? AppLocalizations.of(context)!.chat_infoViewed : AppLocalizations.of(context)!.chat_infoYouViewed,
          subtitle: _formatFull(context, message.viewedAt!),
        ),
      );
    }

    return rows;
  }

  String _formatFull(BuildContext context, DateTime dateTime) =>
      AppLocalizations.of(context)!.chat_infoDateAtTime(
        '${MyDateFormat.toWeekdayMonth(dateTime)} ${dateTime.day}, ${dateTime.year}',
        MyDateFormat.toTime(dateTime),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InfoRowWidget(
      title: title,
      subtitle: subtitle ?? '',
      subTitleMaxLines: 1,
      showAvatar: false,
      showDivider: false,
      leadingWidget: Icon(
        icon,
        size: 20,
        color: iconColor ?? colorScheme.onSurfaceVariant,
      ),
      titleStyle: textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      subtitleStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
    );
  }
}
