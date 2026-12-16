import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;

/// Spec 7 (research 06 B2): a partner's win, asked about from an in-app
/// card (never a push). The draft is fixed copy; no AI writes it.
class WinCard {
  const WinCard({
    required this.eventId,
    required this.title,
    required this.createdAt,
  });

  final String eventId;
  final String title;
  final DateTime createdAt;

  static WinCard fromRow(Map<String, dynamic> row) => WinCard(
    eventId: row['event_id'] as String,
    title: row['title'] as String? ?? '',
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}

/// "{title}! What was the best part?" — the title's own end punctuation is
/// dropped so the question reads once (plan review M6). [l] is the language
/// to write it in; English when a caller has none yet.
String winDraft(String title, [AppLocalizations? l]) {
  final t = title.trim().replaceFirst(RegExp(r'[.!?\s]+$'), '');
  return (l ?? lookupAppLocalizations(const Locale('en'))).wins_draft(t);
}
