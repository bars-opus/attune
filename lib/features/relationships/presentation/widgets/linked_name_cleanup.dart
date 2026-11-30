import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/relationships/data/invite_device_store.dart';
import 'package:attune/home/home_seams.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A linked couple's chat: deletes the partner name R1 kept on this phone
/// (Spec 1 §4.8: only until linking). Shows nothing of its own (owner
/// 2026-11-30: the chat opens at once, R4 no longer stands before it).
class LinkedNameCleanup extends ConsumerStatefulWidget {
  const LinkedNameCleanup({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LinkedNameCleanup> createState() => _LinkedNameCleanupState();
}

class _LinkedNameCleanupState extends ConsumerState<LinkedNameCleanup> {
  @override
  void initState() {
    super.initState();
    final userId = ref.read(homeAuthProvider).currentUser?.id;
    if (userId == null) return;
    try {
      unawaited(
        InviteDeviceStore(
          ref.read(sharedPreferencesProvider),
          userId: userId,
        ).clearPartnerFirstName().catchError((Object _) {}),
      );
    } catch (_) {
      // No prefs: nothing was kept.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
