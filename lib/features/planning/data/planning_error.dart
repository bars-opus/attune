import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:attune/features/subscriptions/data/premium_errors.dart';

/// Every failure the Planning repository throws. The server raises
/// `planning:<code>` with a JSON HINT (migration 20261012200100); this
/// type is the only thing the UI branches on — never message text.
sealed class PlanningError implements Exception {
  const PlanningError();

  /// Permanent errors must never be retried (checklist 3.10).
  bool get isPermanent => this is! PlanningNetwork;
}

/// Not signed in, or the relationship ended/archived. The UI fails
/// closed: it leaves Planning (spec §9).
class PlanningUnauthorized extends PlanningError {
  const PlanningUnauthorized({required this.inactive});
  final bool inactive;
}

/// The server's account gate refused (entry gates fix round, review M-3):
/// `account_not_ready`, or a gated table's RLS, both SQLSTATE 42501. The
/// account still owes consent, a date of birth, a name or a path, or is
/// held. The UI leaves Planning for the onboarding gate.
class PlanningAccountNotReady extends PlanningError {
  const PlanningAccountNotReady();
}

/// Missing or not yours — the server deliberately does not say which.
class PlanningNotFound extends PlanningError {
  const PlanningNotFound();
}

/// Someone saved first. [current] is the server's row as of now.
class PlanningStaleVersion extends PlanningError {
  const PlanningStaleVersion(this.current);
  final Map<String, dynamic> current;
}

class PlanningLimitReached extends PlanningError {
  const PlanningLimitReached(this.limit);
  final String limit;
}

class PlanningInvalidInput extends PlanningError {
  const PlanningInvalidInput(this.field);
  final String field;
}

/// Round 5: a habit already has a mark for that day (one a day for the
/// couple): who marked it and when, so the app can say so.
class PlanningHabitDayTaken extends PlanningInvalidInput {
  const PlanningHabitDayTaken({this.by, this.at}) : super('day');
  final String? by;
  final DateTime? at;
}

/// Round 6: that name or idea is already on the pick list.
class PlanningPickDuplicate extends PlanningInvalidInput {
  const PlanningPickDuplicate() : super('label');
}

/// An amount goal can't go below zero (20261214101000): a take-out larger
/// than it holds, or taking back money a take-out already used.
class PlanningGoalBelowZero extends PlanningInvalidInput {
  const PlanningGoalBelowZero() : super('amount_minor');
}

/// Transient: offline, timeout, 5xx. Safe to retry.
/// Subscriptions phase 3: a start that needs a plan (a plan from a
/// template, a gallery category). Never shown as an error: the paywall.
class PlanningPremiumRequired extends PlanningError implements PremiumRequired {
  const PlanningPremiumRequired(this.need);

  @override
  final PremiumNeed need;
}

class PlanningNetwork extends PlanningError {
  const PlanningNetwork(this.cause);
  final Object cause;
}

PlanningError mapPlanningError(Object error) {
  if (error is PlanningError) return error;
  if (error is PostgrestException) {
    // Planning's own refusals are `planning:*` (below); a bare 42501 is the
    // account gate (`account_not_ready`) or a gated table's RLS.
    if (error.code == '42501') return const PlanningAccountNotReady();
    final premium = premiumNeedOf(error);
    if (premium != null) return PlanningPremiumRequired(premium);
    if (error.code == 'P0001' && error.message.startsWith('planning:')) {
      final detail = _decodeHint(error.hint);
      switch (error.message.substring('planning:'.length)) {
        case 'unauthenticated':
          return const PlanningUnauthorized(inactive: false);
        case 'inactive':
          return const PlanningUnauthorized(inactive: true);
        case 'not_found':
          return const PlanningNotFound();
        case 'stale_version':
          final current = detail['current'];
          return PlanningStaleVersion(
              current is Map ? Map<String, dynamic>.from(current) : const {});
        case 'limit_reached':
          return PlanningLimitReached(detail['limit'] as String? ?? 'unknown');
        case 'invalid_input':
          if (detail['field'] == 'day' && detail['reason'] == 'taken') {
            return PlanningHabitDayTaken(
              by: detail['by'] as String?,
              at: detail['at'] is String ? DateTime.tryParse(detail['at'] as String) : null,
            );
          }
          if (detail['field'] == 'label' && detail['reason'] == 'duplicate') {
            return const PlanningPickDuplicate();
          }
          if (detail['field'] == 'amount_minor' && detail['reason'] == 'below_zero') {
            return const PlanningGoalBelowZero();
          }
          return PlanningInvalidInput(detail['field'] as String? ?? 'unknown');
      }
    }
    // SQLSTATE classes 22 (data) and 23 (integrity) can never succeed on retry.
    final code = error.code ?? '';
    if (code.startsWith('22') || code.startsWith('23')) {
      return const PlanningInvalidInput('unknown');
    }
  }
  return PlanningNetwork(error);
}

Map<String, dynamic> _decodeHint(String? hint) {
  if (hint == null || hint.isEmpty) return const {};
  try {
    final decoded = jsonDecode(hint);
    return decoded is Map<String, dynamic> ? decoded : const {};
  } on FormatException {
    return const {};
  }
}

/// User-facing copy (checklist 5.1, 5.5): actionable, no internals.
String planningErrorMessage(PlanningError error) => switch (error) {
      PlanningUnauthorized(inactive: true) => 'Planning is closed for this relationship.',
      PlanningUnauthorized() => 'Please sign in again to keep planning.',
      // The screens show the localized copy (flow_accountNotReady).
      PlanningAccountNotReady() => 'Finish setting up your account first.',
      PlanningNotFound() => 'That was removed by your partner.',
      PlanningStaleVersion() => 'Your partner just changed this.',
      PlanningLimitReached(limit: 'blocks_per_entry') => 'This page is full. Remove a block to add another.',
      PlanningLimitReached(limit: 'items_per_block') => 'This list is full. Start a new list to add more.',
      PlanningLimitReached(limit: 'categories') => 'You have the most categories allowed. Hide or delete one first.',
      PlanningLimitReached(limit: 'text_plain_chars') => 'That text is too long. Split it into two blocks.',
      PlanningLimitReached(limit: 'pinned_per_category') => 'You can pin up to 20 plans here. Unpin one to pin this.',
      PlanningLimitReached(limit: 'table_rows') => 'This table is full (500 rows). Start a new table to add more.',
      PlanningLimitReached(limit: 'contributions') => 'This goal is full (5,000 entries). Start a new one to keep going.',
      PlanningHabitDayTaken() => 'Already counted for that day.',
      PlanningPickDuplicate() => "That's already on the list.",
      PlanningGoalBelowZero() => 'That would take this goal below zero. Take back a "Deducted" line first.',
      PlanningLimitReached(limit: 'photos_per_block') => 'A photo block holds 10 photos. Add another photo block.',
      PlanningLimitReached() => 'That is over the limit. Make it shorter and try again.',
      PlanningInvalidInput(field: 'title') => 'Give it a title (up to 120 characters).',
      PlanningInvalidInput(field: 'name') => 'Give it a name (up to 40 characters).',
      PlanningInvalidInput(field: 'text') => 'Write something (up to 500 characters).',
      PlanningInvalidInput(field: 'attribute') => 'Some formatting is not supported. Remove it and save again.',
      PlanningInvalidInput(field: 'url') => 'Enter a web address starting with http:// or https://.',
      PlanningInvalidInput(field: 'amount_minor' || 'expense') => 'Enter what it was for and an amount like 12.50.',
      PlanningInvalidInput(field: 'split_share_minor') => "Their share can't be more than the amount.",
      PlanningInvalidInput(field: 'split_pct' || 'split') => 'Enter a percentage from 0 to 100',
      PlanningInvalidInput(field: 'repeat') => 'A bill can repeat every month only.',
      PlanningInvalidInput(field: 'label') => 'Give it a name (up to 120 characters).',
      PlanningInvalidInput(field: 'currency') => 'Pick a currency.',
      PlanningInvalidInput(field: 'columns') => 'Give every column a name (up to 40 characters).',
      PlanningInvalidInput(field: 'path') => "That photo couldn't be added. Try another one.",
      PlanningInvalidInput() => 'That could not be saved. Check it and try again.',
      PlanningNetwork() => 'Could not reach Attune. Check your connection and try again.',
      PlanningPremiumRequired() => 'This is part of Plus.',
    };
