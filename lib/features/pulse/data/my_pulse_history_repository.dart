// Subscriptions phase 3, Task 6: the reader's own private Pulse (Emotional
// safety), week by week. Read through pulse_private_scores' self-only RLS;
// the query names the signed-in user as well, and any row that is not
// theirs is dropped.
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One week of the reader's own score.
class MyPulseWeek {
  const MyPulseWeek({required this.weekEnding, required this.emotionalSafety});

  final DateTime weekEnding;
  final int emotionalSafety;
}

/// Reads up to [limit] of [userId]'s rows, newest first.
typedef MyPulseRowsReader =
    Future<List<Map<String, dynamic>>> Function({
      required String userId,
      required int limit,
    });

class MyPulseHistoryRepository {
  MyPulseHistoryRepository(this._read);

  final MyPulseRowsReader _read;

  /// About six months of weeks.
  static const int weeks = 26;

  /// The user's own weeks, newest first.
  Future<List<MyPulseWeek>> fetch(String userId) async {
    final rows = await _read(userId: userId, limit: weeks);
    final result = [
      for (final row in rows)
        if (row['user_id'] == userId)
          MyPulseWeek(
            weekEnding: DateTime.parse(row['week_ending'] as String),
            emotionalSafety: (row['emotional_safety'] as num).toInt(),
          ),
    ]..sort((a, b) => b.weekEnding.compareTo(a.weekEnding));
    return result;
  }
}

final myPulseHistoryRepositoryProvider = Provider<MyPulseHistoryRepository>((
  ref,
) {
  final supabase = ref.watch(supabaseClientProvider);
  return MyPulseHistoryRepository(
    ({required userId, required limit}) async =>
        List<Map<String, dynamic>>.from(
          await supabase
              .from('pulse_private_scores')
              .select('user_id,week_ending,emotional_safety')
              .eq('user_id', userId)
              .order('week_ending', ascending: false)
              .limit(limit),
        ),
  );
});

/// The signed-in user's weeks; none while signed out.
final myPulseHistoryProvider = FutureProvider.autoDispose<List<MyPulseWeek>>((
  ref,
) async {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  if (userId == null) return const [];
  return ref.watch(myPulseHistoryRepositoryProvider).fetch(userId);
});
