import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart'
    show chatRepositoryProvider;
import 'package:attune/features/pulse/providers/pulse_providers.dart'
    show currentRelationshipIdProvider;
import 'package:attune/features/quiet_states/data/quiet_state_service.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:attune/core/ui/text/large_text.dart';

/// The fixed line a person may choose to send once (research 06 B9 (a)),
/// in the language the app is shown in.
String quietLine(AppLocalizations loc) => loc.quietStates_line;

String _kindLabel(AppLocalizations loc, QuietKind kind) => switch (kind) {
  QuietKind.hardTime => loc.quietStates_hardTime,
  QuietKind.loss => loc.quietStates_loss,
};

/// Settings -> Quiet for a while (Spec 7, B9 (a)).
class QuietStatesScreen extends ConsumerStatefulWidget {
  const QuietStatesScreen({super.key, this.sendLine, this.canSendLine});

  static const routeName = '/settings/quiet';

  /// Sends [quietLine] as an ordinary message; true when it went.
  final Future<bool> Function(String text)? sendLine;

  /// Whether there is an active relationship to send it to (review M11).
  final Future<bool> Function()? canSendLine;

  @override
  ConsumerState<QuietStatesScreen> createState() => _QuietStatesScreenState();
}

class _QuietStatesScreenState extends ConsumerState<QuietStatesScreen> {
  bool _busy = false;

  QuietStateService get _service => ref.read(quietStateServiceProvider);

  Future<bool> _canSend() async {
    final custom = widget.canSendLine;
    if (custom != null) return custom();
    return await ref.read(currentRelationshipIdProvider.future) != null;
  }

  Future<bool> _send(String text) async {
    final custom = widget.sendLine;
    if (custom != null) return custom(text);
    final relationshipId = await ref.read(currentRelationshipIdProvider.future);
    final me = Supabase.instance.client.auth.currentUser?.id;
    if (relationshipId == null || me == null) return false;
    await ref
        .read(chatRepositoryProvider)
        .sendTextMessage(
          relationshipId: relationshipId,
          senderId: me,
          clientMessageId: const Uuid().v4(),
          content: text,
        );
    return true;
  }

  Future<void> _toggle(QuietKind kind, bool on, QuietState? current) async {
    setState(() => _busy = true);
    try {
      if (on) {
        await _service.start(kind);
      } else if (current?.kind == kind) {
        await _service.end();
      }
      ref.invalidate(quietStateProvider);
      final now = await ref.read(quietStateProvider.future);
      if (on && now != null && !now.lineOffered && mounted) {
        await _offerLine();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.quietStates_changeFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _offerLine() async {
    final canSend = await _canSend();
    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;
    final send = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => _LineSheet(canSend: canSend),
    );
    await _service.markLineOffered();
    ref.invalidate(quietStateProvider);
    if (send == true) {
      final sent = await _send(quietLine(loc)).catchError((_) => false);
      if (!sent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.quietStates_sendFailed),
          ),
        );
      }
    }
  }

  Future<void> _end() async {
    setState(() => _busy = true);
    try {
      await _service.end();
      ref.invalidate(quietStateProvider);
    } catch (_) {
      // Settings audit: a calm line, never an uncaught error.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.quietStates_changeFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(quietStateProvider).valueOrNull;
    final enabled = ref.watch(quietStatesEnabledProvider).valueOrNull;
    if (enabled == false) {
      return Scaffold(
        appBar: CircleAppBar(title: Text(loc.quietStates_title)),
        body: Center(
          child: EmptyStateWidget(
            type: EmptyStateType.custom,
            icon: Icons.hourglass_empty_rounded,
            title: loc.quietStates_comingSoon,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CircleAppBar(title: Text(loc.quietStates_title)),
      body: ListView(
        padding: EdgeInsets.all(Spacing.lg.w),
        children: [
          Text(
            loc.quietStates_intro,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Gap(Spacing.lg.h),
          // One card, Settings' height, room between the two (owner
          // 2026-12-02).
          CardInkWell(
            margin: EdgeInsets.zero,
            enableFeedback: false,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.lg,
            ),
            child: Column(
              children: [
          for (final kind in QuietKind.values) ...[
            // The app's divider between the two, the same room either side
            // (owner 2026-12-02).
            if (kind != QuietKind.values.first)
              AppDivider(
                padding: EdgeInsets.symmetric(vertical: Spacing.md.h),
              ),
            InfoRowWidget(
              title: _kindLabel(loc, kind),
              subtitle: '',
              icon:
                  kind == QuietKind.loss
                      ? Icons.spa_outlined
                      : Icons.cloud_outlined,
              isToggleItem: true,
              toggleValue: state?.kind == kind,
              onToggleChanged: (on) {
                if (!_busy) _toggle(kind, on, state);
              },
              showDivider: false,
            ),
          ],
              ],
            ),
          ),
          if (state != null) ...[
            Gap(Spacing.lg.h),
            Text(
              loc.quietStates_until(MyDateFormat.toDate(state.until.toLocal())),
              style: text.bodyLarge,
            ),
            Gap(Spacing.md.h),
            OutlinedButton(
              onPressed: _busy ? null : _end,
              child: Text(loc.quietStates_endNow),
            ),
          ],
        ],
      ),
    );
  }
}

class _LineSheet extends StatelessWidget {
  const _LineSheet({required this.canSend});

  final bool canSend;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: ScrollWhenScaledUp(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              canSend
                  ? loc.quietStates_offerCanSend
                  : loc.quietStates_offerCannotSend,
              style: text.titleMedium,
            ),
            Gap(Spacing.md.h),
            Text(quietLine(loc), style: text.bodyLarge),
            Gap(Spacing.lg.h),
            if (canSend) ...[
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(loc.quietStates_send),
              ),
              Gap(Spacing.sm.h),
            ],
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(loc.quietStates_notNow),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
