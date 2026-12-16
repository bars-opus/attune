// lib/features/ai_assistant/presentation/screens/ask_attune_mode_sheet.dart
//
// The "Ask Attune" mode-choice screen (AI Assistant spec §3): offers the
// two modes on a target message — Assist ("Get ideas") and Understand
// ("Possible ways to read this") — and gates BOTH behind the shared
// consent state (spec §10.1) before either can proceed.
//
// Pushed via MaterialPageRoute from the focused-message-actions menu,
// the same wiring shape message_bubble.dart already uses for the Info
// action (_buildInfoOpener/_openMessageInfo) — see that file's own
// comment on why the NavigatorState is resolved at long-press time
// rather than inside the tapped callback.
//
// Deliberately takes the [Message] itself, matching MessageInfoScreen's
// own reasoning: this is a point-in-time snapshot of what the menu was
// already showing, so the sheet stays consistent with whatever the user
// long-pressed even if the row changes moments later.
library;

import 'package:attune/core/widgets/feedback/error_state.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../chat/domain/entities/message.dart';
import '../../data/models/ai_session_model.dart' show AiSessionKind;
import '../../data/services/ai_session_capabilities.dart';
import '../providers/ai_assistant_providers.dart';
import 'ai_consent_screen.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

import 'ai_session_entry.dart';
import 'assist_sheet.dart';
import 'understand_sheet.dart';
import 'package:attune/core/ui/text/large_text.dart';

class AskAttuneModeSheet extends ConsumerWidget {
  const AskAttuneModeSheet({super.key, required this.message});

  final Message message;

  /// Spec §3: "Understand is available only when
  /// `message.sender_id != auth.uid()`." A UX gate only — the
  /// ai-understand edge function independently enforces the same rule
  /// server-side — but the client must not even offer the option on
  /// the caller's own message.
  bool _understandAvailable(String? currentUserId) {
    if (currentUserId == null) return false;
    return message.senderId != currentUserId;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final understandAvailable = _understandAvailable(currentUserId);

    final relationshipIdAsync = ref.watch(currentRelationshipIdProvider);

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(AppLocalizations.of(context)!.ai_askAttune, style: textTheme.titleMedium),
        leading: CircleBackButton(
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: relationshipIdAsync.when(
        loading:
            () => const Center(child: CircularProgressIndicator()),
        error:
            (_, __) => _AskAttuneErrorState(
              message: AppLocalizations.of(context)!.ai_askLoadError,
            ),
        data: (relationshipId) {
          if (relationshipId == null) {
            return _AskAttuneErrorState(
              message: AppLocalizations.of(context)!.ai_askLoadError,
            );
          }
          return _ConsentGatedModeChoice(
            relationshipId: relationshipId,
            message: message,
            understandAvailable: understandAvailable,
            colorScheme: colorScheme,
            textTheme: textTheme,
          );
        },
      ),
    );
  }
}

class _AskAttuneErrorState extends StatelessWidget {
  const _AskAttuneErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) =>
      Center(child: ErrorStateWidget(title: message, subtitle: ''));
}

/// Watches [aiConsentStatusProvider] for [relationshipId] and renders
/// exactly one of three states (spec §10.1):
///
///  - not yet loaded / error: a loading/error state, no mode offered;
///  - caller has not granted: the disclosure/consent prompt, neither
///    mode proceeds until it resolves;
///  - caller granted but partner has not: the caller's own state plus
///    "Waiting for your partner's consent" — selecting a mode is a
///    no-op, it must not call either edge function;
///  - both granted: the two mode tiles are live.
class _ConsentGatedModeChoice extends ConsumerWidget {
  const _ConsentGatedModeChoice({
    required this.relationshipId,
    required this.message,
    required this.understandAvailable,
    required this.colorScheme,
    required this.textTheme,
  });

  final String relationshipId;
  final Message message;
  final bool understandAvailable;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consentAsync = ref.watch(aiConsentStatusProvider(relationshipId));
    // WATCHED here, not `read` at tap time, and that is a bug fix
    // rather than a style choice.
    //
    // `aiSessionCapabilitiesProvider` is a `FutureProvider`. Nothing in
    // this screen watched it, so the first `container.read(...)` inside
    // the tap handler STARTED the load and returned `AsyncLoading` —
    // `.valueOrNull` was null, the per-kind gate read that as "no
    // session" and fell back to single-turn Assist. MEASURED: a
    // behavioural test of the long-press path failed with
    // `caps=null`, every time, so with the capability ON the FIRST
    // "Get ideas" of an app session would never have opened a session.
    // Watching it here means the load is already in flight while the
    // user is still reading the consent gate and picking a mode.
    //
    // Still fail-closed: a value that has not arrived by the time the
    // user picks is `null`, which the gate reads as off. Watching
    // changes WHEN the answer is known, never what an unknown means.
    final capabilities =
        ref.watch(aiSessionCapabilitiesProvider).valueOrNull;

    return consentAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (_, __) => _AskAttuneErrorState(
              message: AppLocalizations.of(context)!.ai_askLoadError,
          ),
      data: (consent) {
        if (!consent.callerGranted) {
          return _ConsentDisclosure(relationshipId: relationshipId);
        }

        return _ModeChoiceList(
          message: message,
          relationshipId: relationshipId,
          capabilities: capabilities,
          waitingForPartner: !consent.bothGranted,
          understandAvailable: understandAvailable,
          colorScheme: colorScheme,
          textTheme: textTheme,
        );
      },
    );
  }
}

/// Spec §10.1's first-use disclosure: shown before the caller has
/// granted consent for this relationship. Neither mode is offered here
/// at all until consent is granted — this widget's only job is to route
/// to the real, standalone [AiConsentScreen] (Task 8), which owns the
/// actual disclosure copy and the `recordConsent` grant/withdraw calls,
/// so there is exactly one place in the codebase that calls
/// `record_ai_processing_consent`. Re-invalidating on return covers a
/// Decline (nothing changed, harmless re-fetch) and a Grant (surfaces
/// the new state immediately) alike.
class _ConsentDisclosure extends ConsumerWidget {
  const _ConsentDisclosure({required this.relationshipId});

  final String relationshipId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.ai_bothMustAgree,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('ask-attune-review-consent-button'),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AiConsentScreen(relationshipId: relationshipId),
                  ),
                );
                ref.invalidate(aiConsentStatusProvider(relationshipId));
              },
              child: Text(AppLocalizations.of(context)!.ai_reviewContinue),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChoiceList extends StatelessWidget {
  const _ModeChoiceList({
    required this.message,
    required this.relationshipId,
    required this.capabilities,
    required this.waitingForPartner,
    required this.understandAvailable,
    required this.colorScheme,
    required this.textTheme,
  });

  final Message message;

  /// Needed only by the multi-turn session path: `prepare` takes a
  /// `relationship_id`, whereas single-turn Assist derives the pairing
  /// from the target message server-side. Threaded from the ancestor
  /// that already resolved it rather than re-read here, so one value
  /// reaches both the consent gate above and the session below.
  final String relationshipId;

  /// §12's capabilities, resolved by the ancestor that WATCHES them.
  /// `null` means not yet loaded (or the service failed closed), which
  /// the per-kind gate reads as "no session" — see
  /// [_ConsentGatedModeChoice.build]'s note on why this is watched
  /// rather than read at tap time.
  final AiSessionCapabilities? capabilities;
  final bool waitingForPartner;
  final bool understandAvailable;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (waitingForPartner) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.hourglass_empty, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.ai_waitingPartnerConsent,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          _ModeTile(
            key: const ValueKey('ask-attune-mode-assist'),
            icon: Icons.lightbulb_outline,
            title: AppLocalizations.of(context)!.ai_getIdeas,
            subtitle: AppLocalizations.of(context)!.ai_getIdeasSubtitle,
            enabled: !waitingForPartner,
            onTap: waitingForPartner
                ? null
                : () => _chooseAssistKindThenOpen(
                      context,
                      message,
                      relationshipId: relationshipId,
                      capabilities: capabilities,
                    ),
          ),
          const SizedBox(height: 12),
          if (understandAvailable)
            _ModeTile(
              key: const ValueKey('ask-attune-mode-understand'),
              icon: Icons.psychology_outlined,
              title: AppLocalizations.of(context)!.ai_possibleWaysToRead,
              subtitle: AppLocalizations.of(context)!.ai_possibleWaysSubtitle,
              enabled: !waitingForPartner,
              onTap: waitingForPartner
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => UnderstandSheet(message: message),
                        ),
                      ),
            ),
        ],
      ),
    );
  }
}

/// Assist supports two bounded jobs (spec §5.1: Ideas and Nearby), but
/// this screen offers only one "Get ideas" tile, matching the spec's
/// own two-tile layout (Assist vs Understand) exactly — there is no
/// third top-level tile for Nearby. So tapping "Get ideas" asks which
/// of the two Assist jobs the user wants via a lightweight modal picker
/// BEFORE pushing `AssistSheet`, which itself takes a required `kind`
/// (Task 5's own interface) rather than choosing internally.
/// ## PLAN D TASK 9: this is where "Get ideas" becomes a SESSION, and
/// only when the capability for the chosen kind is actually on
///
/// The task brief says to repoint this from
/// `AssistSheet(kind: AssistKind.ideas)` to `AiSessionSheet`. Two
/// things about the real code contradict the brief, and the code wins:
///
/// 1. **"Get ideas" does not open `AssistSheet` directly.** It opens
///    the kind picker below (Ideas / Nearby) and pushes `AssistSheet`
///    with whichever the user chose. So the repoint belongs at the
///    picker's OUTCOME, not at the tile — repointing the tile would
///    have deleted the Nearby choice that the single-turn path offers
///    today.
/// 2. **An unconditional repoint would be a REGRESSION, not a
///    feature.** The six capability flags are OFF in every environment
///    and flip only after Plan D ships (the user's own decision). A
///    session opened against an off capability gets
///    `FEATURE_DISABLED` from `checkEligibility`'s CHECK 0, so
///    "Get ideas" would go from working single-turn Assist to an error
///    screen for every user, today. That is exactly the regression
///    this plan's capability-OFF constraint exists to prevent.
///
/// So the branch is per-kind and reads the §12 capability for the kind
/// the user PICKED, independently (§12 forbids inferring one
/// capability from another):
///
///   * Ideas  -> a session needs `sessionsPrivate || sessionsShared`,
///     the same disjunction `_PreparationView` itself uses to decide
///     whether to offer the Ideas kind at all. Offering a session the
///     sheet would immediately render as unavailable is worse than not
///     offering one.
///   * Nearby -> a session needs `sessionsNearby`, AND a visibility,
///     for the same reason: the sheet refuses with
///     `AppLocalizations.of(context)!.ai_sessionsUnavailable` when either list is empty.
///
/// Otherwise the single-turn `AssistSheet` push below runs **exactly as
/// it does today**, unchanged — which is what every environment gets
/// until an operator flips the flags.
Future<void> _chooseAssistKindThenOpen(
  BuildContext context,
  Message message, {
  required String relationshipId,
  required AiSessionCapabilities? capabilities,
}) async {
  // Subscriptions phase 3: ideas (single-turn or a session) need Couples.
  if (!await ensurePremiumIn(
    context,
    ProviderScope.containerOf(context, listen: false),
    PremiumNeed.couples,
  )) {
    return;
  }
  if (!context.mounted) return;
  final kind = await showModalBottomSheet<AssistKind>(
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: ScrollWhenScaledUp(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('assist-kind-ideas'),
              leading: const Icon(Icons.lightbulb_outline),
              title: Text(AppLocalizations.of(context)!.ai_ideas),
              subtitle: Text(AppLocalizations.of(context)!.ai_ideasSubtitle),
              onTap: () => Navigator.of(sheetContext).pop(AssistKind.ideas),
            ),
            ListTile(
              key: const ValueKey('assist-kind-nearby'),
              leading: const Icon(Icons.place_outlined),
              title: Text(AppLocalizations.of(context)!.ai_nearby),
              subtitle: Text(AppLocalizations.of(context)!.ai_nearbySubtitle),
              onTap: () => Navigator.of(sheetContext).pop(AssistKind.nearby),
            ),
          ],
        ),
        ),
      );
    },
  );
  if (kind == null || !context.mounted) return;

  // [capabilities] is passed IN, already watched by the ancestor —
  // never read here. A `container.read` of a `FutureProvider` nothing
  // watches STARTS the load and hands back `AsyncLoading`, so the
  // first tap of an app session always saw null. See
  // `_ConsentGatedModeChoice.build`.
  //
  // The container is still needed, for RULING 24's flag and for the
  // opener's own post-pop release.
  final container = ProviderScope.containerOf(context, listen: false);
  final sessionKind = _sessionKindFor(kind, capabilities);

  if (sessionKind != null) {
    // RULING 24: one sheet at a time, enforced in the container, not
    // here. The composer's own entry point is in `chat_screen.dart`'s
    // `State`, which this subtree cannot see.
    openAiSessionSheet(
      container: container,
      navigator: Navigator.of(context, rootNavigator: true),
      relationshipId: relationshipId,
      initialKind: sessionKind,
      utcOffsetMinutes: displayedUtcOffsetMinutes(),
      // The long-pressed message, pre-attached as the session's target
      // (this plan's Architecture note: "pre-seeded with the selected
      // message"). `prepare` allowlists `target_message_id`, and this
      // is the only entry point that HAS one -- the composer button
      // names no message.
      targetMessageId: message.id,
      // A DELIBERATE no-op, and the asymmetry with the composer entry
      // point (which scrolls the chat to the new message) is recorded
      // rather than accidental.
      //
      // `share_answer` has already inserted the real
      // `public.messages` row by the time this fires, so the message
      // IS sent — this callback only decides whether the chat scrolls
      // to it. This subtree cannot do that: `AskAttuneModeSheet` is
      // pushed on the ROOT navigator from `message_bubble.dart`, so it
      // holds no handle on the chat screen's scroll controller, and the
      // chat's own realtime subscription will surface the new message
      // on its next tick regardless. Threading a scroll callback down
      // through message_bubble.dart -> message_actions_sheet.dart ->
      // chat_screen.dart is the same three-shared-file change
      // `_chooseAssistKindThenOpen`'s own note already defers for
      // "Edit as my message", and it belongs with that one rather than
      // being half-done here.
      onShared: (_) {},
    );
    return;
  }

  final navigator = Navigator.of(context);
  // `AssistSheet`'s own two completion callbacks both close it; on
  // "Edit as my message" the edited text is popped as this route's
  // result (`AskAttuneModeSheet`'s own push is currently `void` at its
  // call site in message_bubble.dart, so nothing yet reads this value
  // further up — dropping the text into the live chat composer is a
  // deliberate deferral, see this task's report's deviations section:
  // it requires threading a new callback through
  // message_bubble.dart/message_actions_sheet.dart/chat_screen.dart,
  // none of which are in this task's file list, and chat_screen.dart
  // is exactly the kind of shared/composer-state file a surgical task
  // should not touch without a dedicated review of its own).
  navigator.push<String>(
    MaterialPageRoute(
      builder: (_) => AssistSheet(
        message: message,
        kind: kind,
        onShared: () => navigator.pop(),
        onEditAsMine: (text) => navigator.pop(text),
      ),
    ),
  );
}

/// The [AiSessionKind] a multi-turn session would use for [picked], or
/// `null` when a session must not be offered for it and the existing
/// single-turn `AssistSheet` path should run unchanged.
///
/// Exposed to tests via [debugSessionKindFor] so the per-kind gate is
/// asserted on its own, across every combination of the five flags,
/// rather than only through a widget pump that can only reach a few.
///
/// **Each capability is read independently (§12).** No branch infers
/// one from another, and there is deliberately no "any session
/// capability is on" shortcut: `AiSessionCapabilities` does not expose
/// one precisely because it would be the wrong question
/// (`noneAvailable`'s own doc records that).
///
/// A null [capabilities] -- not yet loaded, or the service failed
/// closed -- yields `null`, i.e. today's behaviour. There is no path
/// here that turns an unknown into permission.
AiSessionKind? _sessionKindFor(
  AssistKind picked,
  AiSessionCapabilities? capabilities,
) {
  if (capabilities == null) return null;
  // A session also needs somewhere to BE: `_PreparationView` renders
  // `AppLocalizations.of(context)!.ai_sessionsUnavailable` when no visibility is available, so
  // a kind without one is not an offerable session. Checked for both
  // kinds rather than folded into the Ideas branch, because Nearby
  // sessions carry a visibility too.
  final hasVisibility =
      capabilities.sessionsPrivate || capabilities.sessionsShared;
  if (!hasVisibility) return null;

  return switch (picked) {
    // The same disjunction `_PreparationView` uses to offer the Ideas
    // kind, which here is `hasVisibility` by construction -- written
    // out rather than reusing the variable so the two reads stay
    // legible as the independent §12 questions they are.
    AssistKind.ideas =>
      capabilities.sessionsPrivate || capabilities.sessionsShared
          ? AiSessionKind.ideas
          : null,
    AssistKind.nearby =>
      capabilities.sessionsNearby ? AiSessionKind.nearby : null,
  };
}

/// Test-only seam onto [_sessionKindFor].
@visibleForTesting
AiSessionKind? debugSessionKindFor(
  AssistKind picked,
  AiSessionCapabilities? capabilities,
) => _sessionKindFor(picked, capabilities);

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: colorScheme.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
