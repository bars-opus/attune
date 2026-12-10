import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription_state.dart';
import '../subscription_providers.dart';

/// The premium views the app shows without asking the server, so the free
/// month's reminders can name them (design §7). Only the person's own use;
/// never named to their partner (server, trial_feature_labels).
enum TrialFeature {
  pulseHistory('pulse_history'),
  insights('insights');

  const TrialFeature(this.wire);
  final String wire;
}

/// Shows [child] and, once per visit while the couple is on its free month,
/// tells the server [feature] was opened. Never blocks or changes [child];
/// a failed note is logged by kind only.
class TrialUseNoter extends ConsumerStatefulWidget {
  const TrialUseNoter({super.key, required this.feature, required this.child});

  final TrialFeature feature;
  final Widget child;

  @override
  ConsumerState<TrialUseNoter> createState() => _TrialUseNoterState();
}

class _TrialUseNoterState extends ConsumerState<TrialUseNoter> {
  bool _noted = false;

  @override
  Widget build(BuildContext context) {
    final onTrial = ref.watch(
      subscriptionStateProvider.select((a) {
        final s = a.valueOrNull;
        return s != null && s.enabled && s.source == PlanSource.trial;
      }),
    );
    if (onTrial && !_noted) {
      _noted = true;
      final repo = ref.read(subscriptionRepositoryProvider);
      final feature = widget.feature.wire;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          repo.noteTrialUse(feature).catchError((Object e) {
            debugPrint('trial_use_note_failed: ${e.runtimeType}');
          }),
        );
      });
    }
    return widget.child;
  }
}
