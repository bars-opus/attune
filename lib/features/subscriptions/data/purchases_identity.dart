import 'dart:async';
import 'dart:io';

import 'package:attune/core/config/env.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'purchases_sdk.dart';

final purchasesSdkProvider = Provider<PurchasesSdk>(
  (_) => RevenueCatPurchasesSdk(),
);

/// This platform's RevenueCat public key; null when the build has none (the
/// SDK is then never configured and plans say they aren't available).
final purchasesApiKeyProvider = Provider<String?>((_) {
  if (kIsWeb) return null;
  if (Platform.isIOS) return Environment.revenueCatIosKey;
  if (Platform.isAndroid) return Environment.revenueCatAndroidKey;
  return null;
});

final purchasesIdentityProvider = Provider<PurchasesIdentity>((ref) {
  final identity = PurchasesIdentity(
    ref,
    sdk: ref.watch(purchasesSdkProvider),
    apiKey: ref.watch(purchasesApiKeyProvider),
  );
  identity._start();
  return identity;
});

/// Keeps RevenueCat logged in as the signed-in Supabase user, so a purchase
/// is always recorded against the right person (Spec §8; Phase 1 deferred
/// minor: aliases are not synced, so the app must log in before selling).
class PurchasesIdentity {
  PurchasesIdentity(this._ref, {required PurchasesSdk sdk, String? apiKey})
    : _sdk = sdk,
      _apiKey = apiKey;

  final Ref _ref;
  final PurchasesSdk _sdk;
  final String? _apiKey;

  /// SDK calls run one at a time, in order (a fast A→B switch never logs
  /// in B before A's login has finished).
  Future<void> _chain = Future.value();
  String? _wanted;
  Future<void>? _pending;
  Future<void>? _configured;

  /// False when this build has no RevenueCat key.
  bool get available => _apiKey != null;

  /// The user id RevenueCat is (being) logged in as; null when signed out.
  String? get userId => _wanted;

  void _start() {
    final key = _apiKey;
    if (key == null) return;
    _configured = _enqueue(() => _sdk.configure(key))..ignore();
    _ref.listen<User?>(
      currentUserProvider,
      (_, next) => _follow(next?.id),
      fireImmediately: true,
    );
  }

  void _follow(String? id) {
    if (id == _wanted) return; // a token refresh re-emits the same person
    final hadUser = _wanted != null;
    _wanted = id;
    if (id != null) {
      _pending = _enqueue(() => _sdk.logIn(id))..ignore();
    } else if (hadUser) {
      _pending = _enqueue(_sdk.logOut)..ignore();
    }
  }

  Future<T> _enqueue<T>(Future<T> Function() op) {
    final f = _chain.then((_) => op());
    _chain = f.then((_) {}, onError: (Object _) {});
    return f;
  }

  /// Runs a purchase or restore for the signed-in person inside the SDK
  /// queue: a sign-out or account switch that happens while the store
  /// sheet is open waits until it is done, so the receipt is always posted
  /// to the person who started it (final review I-4). Throws StateError
  /// when signed out, or when the person changed before it could start.
  Future<T> whileSignedIn<T>(
    Future<T> Function() op, {
    String? expectedUserId,
  }) async {
    final id = expectedUserId ?? _wanted;
    if (available && id == null) throw StateError('signed_out');
    await ready;
    if (!available) return op();
    return _enqueue(() async {
      if (_wanted != id) throw StateError('person_changed');
      return op();
    });
  }

  /// Completes once the SDK is configured (prices can load before the
  /// login has finished; nothing is bought before [ready]).
  Future<void> get whenConfigured => _configured ?? Future.value();

  /// Completes once RevenueCat is logged in as the current user. A login
  /// that failed is tried once more; a second failure throws, so nothing
  /// is ever bought under the wrong (or an anonymous) id.
  Future<void> get ready async {
    if (!available) return;
    if (_wanted == null) throw StateError('signed_out');
    try {
      await _pending;
    } catch (_) {
      final id = _wanted;
      if (id == null) return;
      _pending = _enqueue(() => _sdk.logIn(id));
      await _pending;
    }
  }
}
