import 'dart:async';

import 'package:attune/features/auth/providers/auth_provider.dart'
    show authStateProvider;
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A signed-in user with [id].
User userWithId(String id) => User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-11-01T00:00:00Z',
);

/// The app's sign-in on one phone, as the games follow it.
///
/// [overrides] stand in for the app's `authStateProvider` (seeded with the
/// account signed in, then every change [signIn] and [signOut] make, as the
/// real one is seeded from the restored session and fed by
/// onAuthStateChange) and for the games' client, whose `auth.currentUser`
/// is the account signed in. The games' `currentUserIdProvider` is left as
/// it ships: the caching it had is what these drive.
class AuthSwitch {
  AuthSwitch([this.signedIn = 'a']);

  /// Who is signed in now.
  String? signedIn;

  final StreamController<User?> _changes = StreamController.broadcast();

  /// Every auth event, the seed included.
  int events = 0;

  late final FakeGamesClient client = FakeGamesClient(() => signedIn);

  List<Override> get overrides => [
    authStateProvider.overrideWith(
      (ref) => Stream<User?>.multi((controller) {
        events++;
        controller.add(_user(signedIn));
        final sub = _changes.stream.listen(controller.add);
        controller.onCancel = sub.cancel;
      }),
    ),
    supabaseClientProvider.overrideWithValue(client),
  ];

  /// [id] signs in (a new session, or a token refresh when it is the same).
  void signIn(String id) {
    signedIn = id;
    events++;
    _changes.add(userWithId(id));
  }

  /// Nobody is signed in.
  void signOut() {
    signedIn = null;
    events++;
    _changes.add(null);
  }

  Future<void> close() => _changes.close();

  static User? _user(String? id) => id == null ? null : userWithId(id);
}

/// The games' client: says who is signed in, and counts the tables asked
/// for. Every query fails: what is pinned is that it was asked.
class FakeGamesClient extends Fake implements SupabaseClient {
  FakeGamesClient(String? Function() signedIn) : _auth = _FakeAuth(signedIn);

  final _FakeAuth _auth;

  /// How many times each table was asked for.
  final Map<String, int> asked = {};

  @override
  GoTrueClient get auth => _auth;

  @override
  SupabaseQueryBuilder from(String table) {
    asked[table] = (asked[table] ?? 0) + 1;
    throw StateError('offline: $table');
  }
}

class _FakeAuth extends Fake implements GoTrueClient {
  _FakeAuth(this._signedIn);

  final String? Function() _signedIn;

  @override
  User? get currentUser {
    final id = _signedIn();
    return id == null ? null : userWithId(id);
  }
}
