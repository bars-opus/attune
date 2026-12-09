import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';

/// One of the couple's moments in the chat's details: Ask Attune, I
/// noticed…, Share a win, Ask for support, In a hard moment. Moved out of
/// the attachment sheet (owner 2026-12-09): they aren't attachments, and
/// the sheet is for sending things.
class ChatMoment {
  const ChatMoment({
    required this.id,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  /// For the tile's key (`chat-moment-<id>`).
  final String id;
  final String title;
  final IconData icon;
  final VoidCallback onTap;
}

/// The moments as a row of icon tiles at the top of the chat's details.
/// Only the ones whose feature is on are given; none, and it takes no
/// room. Wraps onto a second line with large text rather than squeezing.
class ChatMomentsRow extends StatelessWidget {
  const ChatMomentsRow({super.key, required this.moments});

  final List<ChatMoment> moments;

  @override
  Widget build(BuildContext context) {
    if (moments.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Spacing.xs,
      runSpacing: Spacing.sm,
      children: [for (final m in moments) _MomentTile(moment: m)],
    );
  }
}

class _MomentTile extends StatelessWidget {
  const _MomentTile({required this.moment});

  final ChatMoment moment;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      key: ValueKey('chat-moment-${moment.id}'),
      button: true,
      label: moment.title,
      child: InkWell(
        onTap: moment.onTap,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.lg),
        // The label above names it once; the icon and text are visuals.
        child: ExcludeSemantics(
          child: SizedBox(
            width: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(moment.icon, color: colorScheme.primary),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    moment.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
