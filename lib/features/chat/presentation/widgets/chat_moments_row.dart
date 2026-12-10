import 'package:flutter/widgets.dart';

/// One of the couple's moments in Quick actions: Ask Attune, I noticed…,
/// Share a win, Ask for support, In a hard moment. Moved out of the
/// attachment sheet (owner 2026-12-09): they aren't attachments, and the
/// sheet is for sending things. Shown as pills by ChatQuickActionsOverlay.
class ChatMoment {
  const ChatMoment({
    required this.id,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  /// For the pill's key (`chat-moment-<id>`).
  final String id;
  final String title;

  /// One short line under the title (owner 2026-12-10).
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
}
