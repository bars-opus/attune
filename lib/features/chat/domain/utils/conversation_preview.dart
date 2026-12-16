import 'package:attune/features/chat/domain/entities/conversation.dart';

/// The one-line summary of a conversation's most recent message, shown in
/// the conversations list.
///
/// Shared rather than duplicated: this logic previously existed twice —
/// in conversations_screen and previous_relationships_screen — and both
/// copies handled image and video while omitting audio, so a voice note
/// fell through to the message's own (empty) content and the row rendered
/// a blank subtitle.
String conversationPreviewText(Conversation conversation) {
  final message = conversation.lastMessage;
  if (message == null) return 'No messages yet';
  if (message.isDeleted) {
    return message.isMine
        ? 'You deleted this message'
        : 'This message was deleted';
  }

  final caption = message.content.trim();

  // A shared plan reads as its caption, like a photo, or its title with
  // none (20270110101200): "Plan: Shall we book this?", "Plan: Trip to
  // Accra".
  if (message.mediaType == 'plan') {
    final shown = caption.isNotEmpty ? caption : (message.planTitle ?? '');
    return shown.isEmpty ? 'Plan' : 'Plan: $shown';
  }

  // A shared document reads as its name (owner 2026-12-11). In the app
  // only: a push never names it.
  if (message.mediaType == 'file') {
    final name = message.fileName?.trim();
    // "Document", as the attach menu says (owner 2026-12-12).
    return name == null || name.isEmpty ? 'Document' : 'Document: $name';
  }

  // A location request reads from each side, never its stored words and
  // never a place (send location phase 3).
  if (message.mediaType == 'location_request') {
    return message.isMine ? 'You asked where they are' : 'Asked where you are';
  }

  const labels = <String, String>{
    'image': 'Photo',
    'video': 'Video',
    'audio': 'Voice message',
    'streak': 'Streak',
    // content holds the game's display name (post_game_message), so the
    // caption rule below yields "Game: Snakes and Ladders".
    'game': 'Game',
    'game_trail': 'Game',
    'place': 'Location',
    // A live share reads as itself, never where (send location phase 2).
    'live_location': 'Live location',
    // content is the contact's name (server-set), so this reads "Contact:
    // Kofi Mensah"; never a number (Contacts phase 1).
    'contact': 'Contact',
    // content is the win's title (share_a_win), so this reads "Win: Got
    // the grant!".
    'win': 'Win',
  };

  final label = labels[message.mediaType];
  if (label != null) {
    // A streak reveals nothing before it is opened — not even whether it
    // HAS a caption, since that is itself information about the message.
    // Every other media type appends its caption as usual.
    if (message.mediaType == 'streak') return label;
    // A shared place reads as "Location", never the place's name: the list
    // is glanceable over a shoulder, and where someone is stays in the
    // chat (send location 2026-12-11).
    if (message.mediaType == 'place') return label;
    if (message.mediaType == 'live_location') return label;
    return caption.isEmpty ? label : '$label: $caption';
  }

  return message.content;
}
