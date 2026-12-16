import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/presentation/widgets/invite_card.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_info_tile.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_step_frame.dart';
import 'package:attune/features/onboarding/presentation/widgets/pending_invite_guide.dart';
import 'package:attune/features/relationships/data/relationship_invite_service.dart';

class CouplesWaitingStep extends StatefulWidget {
  const CouplesWaitingStep({
    super.key,
    required this.inviteService,
    required this.onFinish,
    this.onUseAlone,
  });

  final RelationshipInviteService inviteService;
  final VoidCallback onFinish;

  /// After day 7's "Use Attune on my own for now" has withdrawn the invites
  /// (Spec 5, R5-10); defaults to [onFinish].
  final VoidCallback? onUseAlone;

  @override
  State<CouplesWaitingStep> createState() => _CouplesWaitingStepState();
}

class _CouplesWaitingStepState extends State<CouplesWaitingStep> {
  RelationshipInvite? _invite;
  bool _isCreatingInvite = false;
  String? _errorMessage;
  Duration? _age;

  @override
  void initState() {
    super.initState();
    if (widget.inviteService.isConfigured) {
      _createInvite();
      _loadAge();
    }
  }

  Future<void> _loadAge() async {
    final age = await widget.inviteService.inviteAge();
    if (mounted) setState(() => _age = age);
  }

  Future<void> _useAlone() async {
    setState(() {
      _isCreatingInvite = true;
      _errorMessage = null;
    });
    try {
      await widget.inviteService.withdrawPendingInvites();
      if (!mounted) return;
      (widget.onUseAlone ?? widget.onFinish)();
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage =
              error is RelationshipInviteException
                  ? error.message
                  : AppLocalizations.of(context)!
                      .onboarding_couplesWaitingUpdateFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _isCreatingInvite = false);
    }
  }

  Future<void> _createInvite({bool forceNew = false}) async {
    setState(() {
      _isCreatingInvite = true;
      _errorMessage = null;
    });

    try {
      final invite = await widget.inviteService.createInvite(
        forceNew: forceNew,
      );
      if (mounted) setState(() => _invite = invite);
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage =
              error is RelationshipInviteException
                  ? error.message
                  : AppLocalizations.of(context)!
                      .onboarding_couplesWaitingCreateFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _isCreatingInvite = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invite = _invite;
    final loc = AppLocalizations.of(context)!;

    return OnboardingStepFrame(
      title: loc.onboarding_couplesWaitingTitle,
      icon: Icons.person_add_alt_outlined,
      subtitle:
          loc.onboarding_couplesWaitingSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingInfoTile(
            icon: Icons.check_circle_outline,
            title: loc.onboarding_couplesWaitingProfileTitle,
            subtitle: loc.onboarding_couplesWaitingProfileBody,
          ),
          OnboardingInfoTile(
            icon: Icons.favorite_border,
            title: loc.onboarding_couplesWaitingSpaceTitle,
            subtitle: loc.onboarding_couplesWaitingSpaceBody,
          ),
          if (!widget.inviteService.isConfigured)
            OnboardingInfoTile(
              icon: Icons.info_outline,
              title: loc.onboarding_couplesWaitingNoBackendTitle,
              subtitle: loc.onboarding_couplesWaitingNoBackendBody,
            )
          else if (_isCreatingInvite)
            OnboardingInfoTile(
              icon: Icons.pending_actions_outlined,
              title: loc.onboarding_couplesWaitingCreatingTitle,
              subtitle: loc.onboarding_couplesWaitingCreatingBody,
            )
          else if (invite != null)
            InviteCard(invite: invite, )
          else
            OnboardingInfoTile(
              icon: Icons.error_outline,
              title: loc.onboarding_couplesWaitingUnavailableTitle,
              subtitle:
                  _errorMessage ??
                  loc.onboarding_couplesWaitingUnavailableBody,
            ),
          // Fixed gap rather than Spacer: Spacer needs a bounded height, which
          // conflicts with the card.s scroll fallback on short screens.
          Gap(Spacing.xl.h),
          if (_errorMessage != null) ...[
            AppButton(
              label: loc.flow_tryAgain,
              prefixIcon: Icons.refresh,
              variant: ButtonVariant.outline,
              isDisabled: _isCreatingInvite,
              onPressed: _isCreatingInvite ? null : _createInvite,
              size: ButtonSize.small,
              height: OnboardingTokens.actionButtonHeight.h,
            ),
            Gap(Spacing.smMd.h),
          ],
          // Spec 5 (R5-9, R5-10): by how long they have waited.
          PendingInviteGuide(
            age: _age,
            busy: _isCreatingInvite,
            onContinue: widget.onFinish,
            onReflect: widget.onFinish,
            // C4: a plain fetch returns the live invite or mints one.
            onKeepWaiting: _createInvite,
            onUseAlone: _useAlone,
            onInviteSomeoneElse: () => _createInvite(forceNew: true),
          ),
        ],
      ),
    );
  }
}
