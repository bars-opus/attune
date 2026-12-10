// Greetings that set off the day's effect (owner 2026-12-10): "Merry
// Christmas" sent or arriving on Christmas plays the snow on both phones.
// Only messages new to the list and just written count, so history loading
// in, or the chat opened hours later, never replays it.
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';

/// Whether [text] carries one of [look]'s greetings, as words: any case,
/// straight or curly apostrophes, any spacing.
bool isDayGreeting(DayLook look, String text) {
  final plain =
      ' ${text.toLowerCase().replaceAll(RegExp('[’‘`]'), "'").replaceAll(RegExp(r"[^a-z0-9' ]+"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim()} ';
  for (final greeting in look.greetings) {
    if (plain.contains(' $greeting ')) return true;
  }
  return false;
}

/// Watches the chat's messages for a new greeting.
class DayGreetingWatch {
  /// How recent a message must be to play (clocks may differ a little).
  static const fresh = Duration(minutes: 2);

  final _played = <String>{};

  static String _key(Message m) =>
      m.clientMessageId.isEmpty ? m.id : m.clientMessageId;

  /// Whether to play now: a message in [next] that wasn't in [previous],
  /// written within [fresh] of [now], not deleted, carrying a greeting, and
  /// not played before (a sent message keeps its client id when the server
  /// confirms it, so it plays once).
  bool shouldPlay(
    DayLook? look,
    List<Message>? previous,
    List<Message> next,
    DateTime now,
  ) {
    if (look == null) return false;
    final before = {for (final m in previous ?? const <Message>[]) _key(m)};
    var play = false;
    for (final m in next) {
      final key = _key(m);
      if (before.contains(key) || _played.contains(key)) continue;
      if (m.isDeleted) continue;
      if (now.difference(m.createdAt).abs() > fresh) continue;
      if (!isDayGreeting(look, m.content)) continue;
      _played.add(key);
      play = true;
    }
    return play;
  }
}
