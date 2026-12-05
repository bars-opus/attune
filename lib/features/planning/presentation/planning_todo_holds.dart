// The sequential tick (plan 2026-12-04-todos-done-tab-tick-sequence):
// a to-do ticked off (or, on Done, unticked) leaves its list at once, as
// it always has, but the row stays on screen, in its place, until its
// moment is over (the petals, or a short hold); only then do the lists
// let AnimatedKeyedColumn take it out.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/planning_models.dart';

/// How long a ticked row stays when no petals play (Quiet for a while,
/// reduce motion) and an unticked Done row stays, before it leaves.
const planningTodoTickHold = Duration(milliseconds: 400);

/// The longest a ticked row waits for its petals (they run 1800 ms) before
/// it leaves anyway.
const planningTodoPetalsHoldMax = Duration(milliseconds: 2400);

/// Which list a hold is on: the open to-dos (a tick) or Done (an untick).
typedef PlanningTodoHoldsKey = ({String relationshipId, bool done});

/// One row kept on screen after it left its list: the row as it was, the
/// row it sat under ([after]; null: it was first) and its place then
/// ([index], when [after] is gone too).
class PlanningTodoHold {
  const PlanningTodoHold({
    required this.todo,
    required this.after,
    required this.index,
    required this.seq,
  });

  final PlanningTodo todo;
  final String? after;
  final int index;

  /// Which tick this is, so a late end of an older one is ignored.
  final int seq;

  PlanningTodoHold under(String? after) =>
      PlanningTodoHold(todo: todo, after: after, index: index, seq: seq);
}

/// [listed] with every held row put back where it was.
List<PlanningTodo> planningTodosWithHolds(
  List<PlanningTodo> listed,
  Map<String, PlanningTodoHold> holds,
) {
  if (holds.isEmpty) return listed;
  final out = [...listed];
  final ids = {for (final t in out) t.id};
  for (final h in holds.values) {
    if (!ids.add(h.todo.id)) continue;
    final after = h.after;
    final i = after == null ? -1 : out.indexWhere((t) => t.id == after);
    final at =
        after == null
            ? 0
            : i >= 0
            ? i + 1
            : h.index.clamp(0, out.length);
    out.insert(at, h.todo);
  }
  return out;
}

/// The rows held on one list, by id, in the order they were held.
class PlanningTodoHolds
    extends
        AutoDisposeFamilyNotifier<
          Map<String, PlanningTodoHold>,
          PlanningTodoHoldsKey
        > {
  final Map<String, Timer> _timers = {};
  int _seq = 0;
  bool _alive = true;

  @override
  Map<String, PlanningTodoHold> build(PlanningTodoHoldsKey arg) {
    _alive = true;
    ref.onDispose(() {
      _alive = false;
      for (final t in _timers.values) {
        t.cancel();
      }
      _timers.clear();
    });
    return const {};
  }

  bool isHeld(String id) => state.containsKey(id);

  /// Keeps [t] on screen where it shows now in [listed] (its list before it
  /// leaves). Returns this hold's number for [release] and [restore].
  int hold(PlanningTodo t, {required List<PlanningTodo> listed}) {
    final shown = planningTodosWithHolds(listed, state);
    final i = shown.indexWhere((x) => x.id == t.id);
    final seq = ++_seq;
    _timers.remove(t.id)?.cancel();
    state = {
      ...state,
      t.id: PlanningTodoHold(
        todo: t,
        after: i > 0 ? shown[i - 1].id : null,
        index: i < 0 ? shown.length : i,
        seq: seq,
      ),
    };
    return seq;
  }

  /// Lets hold [seq] of [id] go after [delay] (unless it goes sooner).
  void releaseAfter(String id, int seq, Duration delay) {
    if (!_alive || state[id]?.seq != seq) return;
    _timers.remove(id)?.cancel();
    _timers[id] = Timer(delay, () => release(id, seq: seq));
  }

  /// The row's moment is over and it has left its list: it goes (rows held
  /// under it now sit under the row it sat under).
  void release(String id, {required int seq}) => _drop(id, seq, left: true);

  /// The row is back in its list (Undo, or a failure put it back): it stays,
  /// as an ordinary row.
  void restore(String id, {required int seq}) => _drop(id, seq, left: false);

  void _drop(String id, int seq, {required bool left}) {
    final h = state[id];
    if (!_alive || h == null || h.seq != seq) return;
    _timers.remove(id)?.cancel();
    state = {
      for (final e in state.entries)
        if (e.key != id)
          e.key: left && e.value.after == id ? e.value.under(h.after) : e.value,
    };
  }
}

final planningTodoHoldsProvider = NotifierProvider.autoDispose.family<
  PlanningTodoHolds,
  Map<String, PlanningTodoHold>,
  PlanningTodoHoldsKey
>(PlanningTodoHolds.new);
