import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The account signed in on the phone, which can change in one app run, as
/// Supabase's does on a sign-out and a sign-in: set [userId] to switch it.
///
/// Handed to thirtySixOverrides as `account`, the game's client is [client]
/// and the game's own id providers, partner's name and "who is signed in
/// now" keep their production bodies: the cached ones read the account
/// once and keep it; "now" asks [client] each time.
///
/// [client] answers `auth.currentUser` from [userId]. Its table reads and
/// functions go to [server] when one is given (a real client over a mock
/// HTTP server); without one they are not answered.
class ThirtySixSwitchingAccount {
  ThirtySixSwitchingAccount({this.userId = 'user-a', SupabaseClient? server})
    : _server = server;

  String? userId;
  final SupabaseClient? _server;

  late final SupabaseClient client = _AccountClient(this);
}

class _AccountClient extends Fake implements SupabaseClient {
  _AccountClient(this._account);

  final ThirtySixSwitchingAccount _account;

  @override
  GoTrueClient get auth => _AccountAuth(_account);

  @override
  SupabaseQueryBuilder from(String table) {
    final server = _account._server;
    if (server == null) throw UnimplementedError('from($table)');
    return server.from(table);
  }

  @override
  PostgrestFilterBuilder<T> rpc<T>(
    String fn, {
    Map<String, dynamic>? params,
    dynamic get = false,
  }) {
    final server = _account._server;
    if (server == null) throw UnimplementedError('rpc($fn)');
    return server.rpc<T>(fn, params: params, get: get);
  }
}

class _AccountAuth extends Fake implements GoTrueClient {
  _AccountAuth(this._account);

  final ThirtySixSwitchingAccount _account;

  @override
  User? get currentUser {
    final id = _account.userId;
    return id == null
        ? null
        : User(
          id: id,
          appMetadata: const {},
          userMetadata: const {},
          aud: 'authenticated',
          createdAt: '2026-11-01T00:00:00Z',
        );
  }
}
