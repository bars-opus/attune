import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'dart:typed_data';

import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/chat/data/repositories/chat_import_repository.dart';
import 'package:attune/features/chat/domain/entities/chat_import.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/services/whatsapp_chat_parser.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ChatImportScreen extends ConsumerStatefulWidget {
  const ChatImportScreen({super.key, required this.conversation});

  final Conversation conversation;

  @override
  ConsumerState<ChatImportScreen> createState() => _ChatImportScreenState();
}

class _ChatImportScreenState extends ConsumerState<ChatImportScreen> {
  static const _policyVersion = 'chat-import-1.0';
  final _parser = const WhatsAppChatParser();
  ParsedChatImport? _parsed;
  List<ChatImportRequest> _requests = const [];
  List<ChatImportJob> _jobs = const [];
  final Map<String, String> _mapping = {};
  bool _loading = true;
  bool _working = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_reload);
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = ref.read(chatImportRepositoryProvider);
      final results = await Future.wait([
        repository.listRequests(widget.conversation.relationshipId),
        repository.listJobs(widget.conversation.relationshipId),
      ]);
      if (!mounted) return;
      setState(() {
        _requests = results[0] as List<ChatImportRequest>;
        _jobs = results[1] as List<ChatImportJob>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context)!.chat_importUnavailable;
      });
    }
  }

  Future<void> _pickExport() async {
    final loc = AppLocalizations.of(context)!;
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['txt', 'zip'],
      withData: true,
    );
    if (result == null) return;
    final file = result.files.single;
    final Uint8List? bytes = file.bytes;
    if (bytes == null) {
      _showError(loc.chat_importFileUnreadable);
      return;
    }
    try {
      final parsed = _parser.parse(bytes: bytes, fileName: file.name);
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      if (!mounted) return;
      setState(() {
        _parsed = parsed;
        _mapping.clear();
        _error = null;
      });
    } on ChatImportParseException catch (error) {
      _showError(error.messageText(loc));
    } catch (_) {
      _showError(loc.chat_importExportUnreadable);
    }
  }

  Future<void> _createRequest() async {
    final parsed = _parsed;
    if (parsed == null || !_mappingIsValid(parsed)) return;
    await _run(() async {
      await ref
          .read(chatImportRepositoryProvider)
          .createRequest(
            relationshipId: widget.conversation.relationshipId,
            policyVersion: _policyVersion,
            parsed: parsed,
          );
      await _reload();
    });
  }

  Future<void> _respond(ChatImportRequest request, bool approve) async {
    await _run(() async {
      await ref
          .read(chatImportRepositoryProvider)
          .respond(
            requestId: request.id,
            policyVersion: request.policyVersion,
            approve: approve,
          );
      await _reload();
    });
  }

  Future<void> _upload(ChatImportRequest request) async {
    final parsed = _parsed;
    if (parsed == null || !_mappingIsValid(parsed)) return;
    if (parsed.fingerprint != request.fileFingerprint) {
      _showError(AppLocalizations.of(context)!.chat_importChooseSameExport);
      return;
    }
    await _run(() async {
      await ref
          .read(chatImportRepositoryProvider)
          .uploadParsedMessages(
            requestId: request.id,
            parsed: parsed,
            senderMapping: _mapping,
          );
      await _reload();
    });
  }

  Future<void> _delete(ChatImportJob job) async {
    await _run(() async {
      await ref.read(chatImportRepositoryProvider).deleteImport(job.id);
      await _reload();
    });
  }

  Future<void> _revoke(ChatImportRequest request) async {
    await _run(() async {
      await ref.read(chatImportRepositoryProvider).revokeRequest(request.id);
      await _reload();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    final loc = AppLocalizations.of(context)!;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await action();
    } catch (_) {
      _showError(
        loc.chat_importActionFailed,
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  bool _mappingIsValid(ParsedChatImport parsed) {
    return _mapping.keys.toSet().containsAll(parsed.participantLabels) &&
        _mapping.values.toSet().length == 2;
  }

  void _showError(String message) {
    if (mounted) setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final activeRequests = _requests.where(
      (request) =>
          !{
            ChatImportRequestState.declined,
            ChatImportRequestState.deleted,
            ChatImportRequestState.revoked,
          }.contains(request.state),
    );
    final active = activeRequests.isEmpty ? null : activeRequests.first;
    final latestDeclined = _requests.where(
      (request) => request.state == ChatImportRequestState.declined,
    );
    final declinedInCooldown =
        latestDeclined.isNotEmpty &&
        latestDeclined.first.decidedAt != null &&
        latestDeclined.first.decidedAt!.isAfter(
          DateTime.now().subtract(const Duration(days: 7)),
        );

    return Scaffold(
      appBar: CircleAppBar(title: Text(AppLocalizations.of(context)!.chat_importTitle)),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const _DisclosureCard(),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (active == null && declinedInCooldown)
                    _StatusCard(
                      title: AppLocalizations.of(context)!.chat_importDeclinedTitle,
                      body:
                          AppLocalizations.of(context)!.chat_importDeclinedBody,
                    )
                  else if (active == null)
                    _NewImportCard(
                      parsed: _parsed,
                      mapping: _mapping,
                      currentUserId: user?.id,
                      partnerId: widget.conversation.partnerId,
                      partnerName: widget.conversation.partnerName,
                      working: _working,
                      onPick: _pickExport,
                      onMappingChanged: () => setState(() {}),
                      onRequest: _createRequest,
                    )
                  else if (active.state ==
                      ChatImportRequestState.pendingPartnerConsent)
                    active.approverId == user?.id
                        ? _DecisionCard(
                          working: _working,
                          onApprove: () => _respond(active, true),
                          onDecline: () => _respond(active, false),
                        )
                        : _StatusCard(
                          title: AppLocalizations.of(context)!.chat_importWaitingTitle,
                          body:
                              AppLocalizations.of(context)!.chat_importWaitingBody,
                        )
                  else if (active.state == ChatImportRequestState.approved ||
                      active.state == ChatImportRequestState.failed)
                    active.uploaderId == user?.id
                        ? _ApprovedUploadCard(
                          parsed: _parsed,
                          mapping: _mapping,
                          currentUserId: user?.id,
                          partnerId: widget.conversation.partnerId,
                          partnerName: widget.conversation.partnerName,
                          working: _working,
                          onPick: _pickExport,
                          onMappingChanged: () => setState(() {}),
                          onUpload: () => _upload(active),
                        )
                        : _StatusCard(
                          title: AppLocalizations.of(context)!.chat_importApprovedTitle,
                          body:
                              AppLocalizations.of(context)!.chat_importApprovedBody,
                        )
                  else
                    _ProcessingStatusCard(
                      completed:
                          active.state == ChatImportRequestState.completed,
                      safetyProcessing:
                          active.state ==
                          ChatImportRequestState.processingSafety,
                      working: _working,
                      onRevoke: () => _revoke(active),
                    ),
                  if (_jobs.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.of(context)!.chat_importHistory,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ..._jobs.map(
                      (job) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          AppLocalizations.of(context)!.chat_importProgress(job.importedCount, job.expectedCount),
                        ),
                        subtitle: Text(job.state.replaceAll('_', ' ')),
                        trailing:
                            job.state == 'deleted'
                                ? null
                                : TextButton(
                                  onPressed:
                                      _working ? null : () => _delete(job),
                                  child: Text(AppLocalizations.of(context)!.chat_delete),
                                ),
                      ),
                    ),
                  ],
                ],
              ),
    );
  }
}

class _DisclosureCard extends StatelessWidget {
  const _DisclosureCard();

  @override
  Widget build(BuildContext context) => CardInkWell(
    enableFeedback: false,
    padding: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.chat_importConsentTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(context)!.chat_importConsentBody,
          ),
        ],
      ),
    ),
  );
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.title, required this.body});
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) =>
      CardInkWell(
        padding: EdgeInsets.zero,
        enableFeedback: false,
        child: ListTile(title: Text(title), subtitle: Text(body)),
      );
}

class _ProcessingStatusCard extends StatelessWidget {
  const _ProcessingStatusCard({
    required this.completed,
    required this.safetyProcessing,
    required this.working,
    required this.onRevoke,
  });
  final bool completed;
  final bool safetyProcessing;
  final bool working;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) => CardInkWell(
    enableFeedback: false,
    padding: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            completed ? AppLocalizations.of(context)!.chat_importCompleteTitle : AppLocalizations.of(context)!.chat_importInProgressTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            safetyProcessing
                ? AppLocalizations.of(context)!.chat_importSafetyPending
                : completed
                ? AppLocalizations.of(context)!.chat_importCompleteBody
                : AppLocalizations.of(context)!.chat_importProcessing,
          ),
          if (!completed) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: working ? null : onRevoke,
              child: Text(AppLocalizations.of(context)!.chat_importRevoke),
            ),
          ],
        ],
      ),
    ),
  );
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.working,
    required this.onApprove,
    required this.onDecline,
  });
  final bool working;
  final VoidCallback onApprove;
  final VoidCallback onDecline;
  @override
  Widget build(BuildContext context) => CardInkWell(
    enableFeedback: false,
    padding: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppLocalizations.of(context)!.chat_importDecisionTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.chat_importDecisionBody,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: working ? null : onApprove,
            child: Text(AppLocalizations.of(context)!.chat_importApprove),
          ),
          TextButton(
            onPressed: working ? null : onDecline,
            child: Text(AppLocalizations.of(context)!.chat_importDecline),
          ),
        ],
      ),
    ),
  );
}

class _NewImportCard extends StatelessWidget {
  const _NewImportCard({
    required this.parsed,
    required this.mapping,
    required this.currentUserId,
    required this.partnerId,
    required this.partnerName,
    required this.working,
    required this.onPick,
    required this.onMappingChanged,
    required this.onRequest,
  });
  final ParsedChatImport? parsed;
  final Map<String, String> mapping;
  final String? currentUserId;
  final String partnerId;
  final String partnerName;
  final bool working;
  final VoidCallback onPick;
  final VoidCallback onMappingChanged;
  final VoidCallback onRequest;
  @override
  Widget build(BuildContext context) => _MappingCard(
    title: AppLocalizations.of(context)!.chat_importChooseExport,
    parsed: parsed,
    mapping: mapping,
    currentUserId: currentUserId,
    partnerId: partnerId,
    partnerName: partnerName,
    working: working,
    onPick: onPick,
    onMappingChanged: onMappingChanged,
    actionLabel: AppLocalizations.of(context)!.chat_importRequestConsent,
    onAction: onRequest,
  );
}

class _ApprovedUploadCard extends StatelessWidget {
  const _ApprovedUploadCard({
    required this.parsed,
    required this.mapping,
    required this.currentUserId,
    required this.partnerId,
    required this.partnerName,
    required this.working,
    required this.onPick,
    required this.onMappingChanged,
    required this.onUpload,
  });
  final ParsedChatImport? parsed;
  final Map<String, String> mapping;
  final String? currentUserId;
  final String partnerId;
  final String partnerName;
  final bool working;
  final VoidCallback onPick;
  final VoidCallback onMappingChanged;
  final VoidCallback onUpload;
  @override
  Widget build(BuildContext context) => _MappingCard(
    title: AppLocalizations.of(context)!.chat_importConsentReceived,
    parsed: parsed,
    mapping: mapping,
    currentUserId: currentUserId,
    partnerId: partnerId,
    partnerName: partnerName,
    working: working,
    onPick: onPick,
    onMappingChanged: onMappingChanged,
    actionLabel: AppLocalizations.of(context)!.chat_importBegin,
    onAction: onUpload,
  );
}

class _MappingCard extends StatelessWidget {
  const _MappingCard({
    required this.title,
    required this.parsed,
    required this.mapping,
    required this.currentUserId,
    required this.partnerId,
    required this.partnerName,
    required this.working,
    required this.onPick,
    required this.onMappingChanged,
    required this.actionLabel,
    required this.onAction,
  });
  final String title;
  final ParsedChatImport? parsed;
  final Map<String, String> mapping;
  final String? currentUserId;
  final String partnerId;
  final String partnerName;
  final bool working;
  final VoidCallback onPick;
  final VoidCallback onMappingChanged;
  final String actionLabel;
  final VoidCallback onAction;
  @override
  Widget build(BuildContext context) {
    final mappingConfirmed =
        parsed != null &&
        mapping.keys.toSet().containsAll(parsed!.participantLabels) &&
        mapping.values.toSet().length == 2;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: working ? null : onPick,
              child: Text(
                parsed == null
                    ? AppLocalizations.of(context)!.chat_importSelectFile
                    : AppLocalizations.of(context)!.chat_importChooseDifferent,
              ),
            ),
            if (parsed != null) ...[
              const SizedBox(height: 12),
              Text(
                MyDateFormat.join([AppLocalizations.of(context)!.chat_importTextMessages(parsed!.messages.length), AppLocalizations.of(context)!.chat_importDateRange(
                  parsed!.firstMessageAt.toLocal().toString().split(' ').first,
                  parsed!.lastMessageAt.toLocal().toString().split(' ').first,
                )]),
              ),
              const SizedBox(height: 12),
              ...parsed!.participantLabels.map(
                (label) => GlassSelect<String?>(
                  value: mapping[label],
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.chat_importWhoIs(label)),
                  items: [(currentUserId, AppLocalizations.of(context)!.chat_importMe), (partnerId, partnerName)],
                  onChanged:
                      working
                          ? null
                          : (value) {
                            if (value != null) mapping[label] = value;
                            onMappingChanged();
                          },
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: working || !mappingConfirmed ? null : onAction,
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
