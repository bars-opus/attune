// Contacts phase 2 (docs/superpowers/specs/2026-12-11-contacts-design.md):
// "Send in chat" from a Planning Contacts block. The contact goes to the
// couple's own chat as a contact card, through the chat's own send path
// (ChatController.sendContactMessage: the outbox, the optimistic row, the
// server's checks), never a second way of sending.
import 'package:attune/core/contacts/contact_actions_sheet.dart'
    show ContactExtraAction;
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart'
    show
        ChatController,
        chatContactSharingEnabledProvider,
        chatControllerProvider,
        chatPlanSharingEnabledProvider,
        conversationsProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sends [card] to the couple chat of [relationshipId]. True when the chat
/// queued it (the outbox sends it); false when there is no chat to send in
/// (none for this couple, or it is paused or ended) or the chat queued
/// nothing.
typedef PlanningContactSender =
    Future<bool> Function(
      WidgetRef ref,
      String relationshipId,
      ContactCard card,
    );

/// The couple's own chat for [relationshipId], when it can take a message.
/// Never another chat: a contact only goes where the plan belongs.
Conversation? planningCoupleChatFor(
  List<Conversation> conversations,
  String relationshipId,
) {
  for (final c in conversations) {
    if (c.relationshipId == relationshipId && c.canSend) return c;
  }
  return null;
}

/// The real sender: finds the couple chat and sends through its controller,
/// listened to only for the send so it is put away as a chat left would be
/// (an open chat screen shares the same controller).
Future<bool> sendPlanningContactToChat(
  WidgetRef ref,
  String relationshipId,
  ContactCard card,
  // False when the chat queued nothing (final review M-6).
) => _sendInCoupleChat(ref, relationshipId, (c) => c.sendContactMessage(card));

/// Finds the couple chat for [relationshipId] and runs [send] on its
/// controller, listened to only for the send so it is put away as a chat
/// left would be (an open chat screen shares the same controller). False
/// with no chat that can take a message.
Future<bool> _sendInCoupleChat(
  WidgetRef ref,
  String relationshipId,
  Future<bool> Function(ChatController chat) send,
) async {
  final List<Conversation> conversations;
  try {
    conversations = await ref.read(conversationsProvider.future);
  } catch (_) {
    return false;
  }
  final chat = planningCoupleChatFor(conversations, relationshipId);
  if (chat == null) return false;
  final sub = ref.listenManual(
    chatControllerProvider(chat).notifier,
    (_, __) {},
  );
  try {
    return await send(sub.read());
  } finally {
    sub.close();
  }
}

/// Overridden in tests with a fake.
final planningContactSenderProvider = Provider<PlanningContactSender>(
  (ref) => sendPlanningContactToChat,
);

/// Whether "Send in chat" is offered: the chat's contact sharing switch.
final planningContactSendEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(chatContactSharingEnabledProvider.future),
);

/// Sends [card] to the couple chat of [relationshipId] and says how it went
/// ("Kofi Mensah was sent to" and the chat's name), for every Planning place that
/// holds a contact (the Contacts block, a table's contact cell, an item).
Future<void> sendPlanningContactInChat(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  ContactCard card,
) async {
  final send = ref.read(planningContactSenderProvider);
  // The chat by the name the couple chose, "Couples" without one, as the
  // chat itself is called then.
  final chatName = coupleLabel(
    ref.read(coupleNameProvider(relationshipId)).valueOrNull,
  );
  final sent = await send(ref, relationshipId, card);
  if (!context.mounted) return;
  if (sent) {
    context.showInfoSnackbar(
      AppLocalizations.of(context)!.planning_contactShareSent(card.name, chatName),
    );
  } else {
    context.showErrorSnackbar(
      AppLocalizations.of(context)!.planning_contactShareContactFailed,
    );
  }
}

/// The actions sheet's "Send in chat", or nothing while contact sharing is
/// off. [context] is the place the sheet was opened from (it outlives the
/// sheet, which closes before the action runs).
List<ContactExtraAction> planningSendInChatAction(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  ContactCard card,
) => [
  if (ref.read(planningContactSendEnabledProvider).valueOrNull ?? false)
    ContactExtraAction(
      key: const ValueKey('contact-send-in-chat'),
      label: AppLocalizations.of(context)!.planning_contactShareSendInChat,
      icon: Icons.send_outlined,
      onTap: () => sendPlanningContactInChat(context, ref, relationshipId, card),
    ),
];

// A whole plan sent from its own menu (owner 2026-12-11): the same plan
// card the chat's Attach > Plans sends, with no caption, to the couple's
// own chat only.

/// What the plan card shows until the server's row lands (the server
/// writes its own from the plan).
typedef PlanningPlanShare =
    ({
      String entryId,
      String title,
      String categoryName,
      String categoryIcon,
      String categoryColor,
    });

/// Sends [plan] to the couple chat of [relationshipId]; true when queued.
typedef PlanningPlanSender =
    Future<bool> Function(
      WidgetRef ref,
      String relationshipId,
      PlanningPlanShare plan,
    );

/// The real sender, through ChatController.sendPlanMessage.
Future<bool> sendPlanningPlanToChat(
  WidgetRef ref,
  String relationshipId,
  PlanningPlanShare plan,
) => _sendInCoupleChat(
  ref,
  relationshipId,
  (c) => c.sendPlanMessage(
    planningEntryId: plan.entryId,
    title: plan.title,
    categoryName: plan.categoryName,
    categoryIcon: plan.categoryIcon,
    categoryColor: plan.categoryColor,
  ),
);

/// Overridden in tests with a fake.
final planningPlanSenderProvider = Provider<PlanningPlanSender>(
  (ref) => sendPlanningPlanToChat,
);

/// Whether a plan's menu offers "Send in chat": the chat's plan sharing
/// switch.
final planningPlanSendEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(chatPlanSharingEnabledProvider.future),
);

/// Sends [plan] to the couple chat and says how it went ("Trip to Accra
/// was sent to" and the chat's name).
Future<void> sendPlanningPlanInChat(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningPlanShare plan,
) async {
  final send = ref.read(planningPlanSenderProvider);
  final chatName = coupleLabel(
    ref.read(coupleNameProvider(relationshipId)).valueOrNull,
  );
  final sent = await send(ref, relationshipId, plan);
  if (!context.mounted) return;
  if (sent) {
    context.showInfoSnackbar(
      AppLocalizations.of(context)!.planning_contactShareSent(plan.title, chatName),
    );
  } else {
    context.showErrorSnackbar(
      AppLocalizations.of(context)!.planning_contactSharePlanFailed,
    );
  }
}
