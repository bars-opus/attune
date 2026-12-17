// lib/features/quiz/presentation/widgets/share_quiz_button.dart
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What sharing shows, and where else a shared result goes. A shared
/// conflict or communication result is read by Your monthly summary
/// (generate-verdict); what feels loving never is (owner 2026-12-17).
String shareQuizConfirmationMessage(String quizType) {
  final visibleData = switch (quizType) {
    'conflict' => 'your five tendency scores and summary',
    'communication' => 'your four tendency scores and summary',
    _ => 'your current quiz result and summary',
  };
  final summary = switch (quizType) {
    'conflict' || 'communication' =>
      ' It will also be part of Your monthly summary, which our AI provider '
          'writes for you both.',
    _ => '',
  };
  return 'They will see $visibleData. They will not see your individual '
      'answers or previous results.$summary You can stop sharing at any time.';
}

class ShareQuizButton extends ConsumerStatefulWidget {
  final String quizType;
  final Object result;

  const ShareQuizButton({
    super.key,
    required this.quizType,
    required this.result,
  });

  @override
  ConsumerState<ShareQuizButton> createState() => _ShareQuizButtonState();
}

class _ShareQuizButtonState extends ConsumerState<ShareQuizButton> {
  bool _isSharing = false;
  bool _hasShared = false;

  @override
  void initState() {
    super.initState();
    _checkShareStatus();
  }

  Future<void> _checkShareStatus() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final shared = await ref.read(
      hasSharedQuizProvider((widget.quizType, userId)).future,
    );
    if (mounted) {
      setState(() {
        _hasShared = shared;
      });
    }
  }

  Future<void> _shareWithPartner() async {
    setState(() => _isSharing = true);

    try {
      await ref.read(
        shareQuizResultProvider((quizType: widget.quizType)).future,
      );

      setState(() {
        _hasShared = true;
        _isSharing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Result shared with partner')),
        );
      }
    } catch (e) {
      setState(() => _isSharing = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to share: $e')));
      }
    }
  }

  Future<void> _stopSharing() async {
    setState(() => _isSharing = true);
    try {
      await ref.read(stopSharingQuizProvider(widget.quizType).future);
      if (!mounted) return;
      setState(() {
        _hasShared = false;
        _isSharing = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Result is private again')));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSharing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not stop sharing. Try again.')),
      );
    }
  }

  Future<void> _showShareConfirmation() async {
    final partnerName =
        ref.read(partnerNameProvider).valueOrNull ?? 'your partner';

    final share = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: 'Share with $partnerName?',
      message: shareQuizConfirmationMessage(widget.quizType),
      confirmText: 'Yes, share it',
    );
    if (share && mounted) _shareWithPartner();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final relationshipMode = ref.watch(userRelationshipModeProvider);

    if (relationshipMode.valueOrNull != 'couples') {
      return const SizedBox.shrink();
    }

    if (_hasShared) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: Spacing.md.h),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 20, color: colorScheme.primary),
                Gap(Spacing.sm.w),
                Text(
                  'Shared with partner',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _isSharing ? null : _stopSharing,
            child: const Text('Stop sharing'),
          ),
        ],
      );
    }

    return AppButton(
      label: 'Share with partner',
      onPressed: _isSharing ? null : _showShareConfirmation,
      size: ButtonSize.large,
      width: double.infinity,
      isLoading: _isSharing,
    );
  }
}
