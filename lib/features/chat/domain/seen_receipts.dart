import 'package:attune/features/chat/utils/chat_text.dart';
import 'package:flutter/foundation.dart';

/// What `get_seen_receipts` / `set_seen_receipts` return: my own vote and
/// the couple's effective state. Never the partner's row (Spec 1a Task 2).
@immutable
class SeenReceipts {
  const SeenReceipts({required this.mine, required this.effective});

  static const off = SeenReceipts(mine: false, effective: false);

  factory SeenReceipts.fromJson(Object? raw) {
    if (raw is! Map) return off;
    return SeenReceipts(
      mine: raw['mine'] == true,
      effective: raw['effective'] == true,
    );
  }

  final bool mine;
  final bool effective;

  @override
  bool operator ==(Object other) =>
      other is SeenReceipts &&
      other.mine == mine &&
      other.effective == effective;

  @override
  int get hashCode => Object.hash(mine, effective);

  @override
  String toString() => 'SeenReceipts(mine: $mine, effective: $effective)';
}

/// Copy for "Show when we've seen things" (Spec 1a; research 06 §3 F4), in
/// English; the chat reads the same words from the language file in the
/// person's language. Verbatim strings; the subtitle never says who turned
/// it off.
final seenReceiptsTitle = chatEnglish().chat_seenReceiptsTitle;

final seenReceiptsAsk1Line = chatEnglish().chat_seenReceiptsAsk1Line;

final seenReceiptsFailureCopy = chatEnglish().chat_seenReceiptsFailure;

String seenReceiptsSubtitle(SeenReceipts s) {
  final t = chatEnglish();
  if (s.effective) return t.chat_seenReceiptsOn;
  if (s.mine) return t.chat_seenReceiptsMineOn;
  return t.chat_seenReceiptsOff;
}
