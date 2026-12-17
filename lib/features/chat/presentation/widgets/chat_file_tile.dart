import 'dart:io';

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/services/chat_file_picker.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A shared document in a chat bubble (owner 2026-12-11): the type's
/// badge, the name it was sent with, its type and size. Tap to open. While
/// it sends, a ring shows the upload (its centre stops it, as on photos);
/// while a received file downloads, the ring shows that.
class ChatFileTile extends ConsumerStatefulWidget {
  const ChatFileTile({
    super.key,
    required this.message,
    required this.color,
    this.onCancel,
  });

  final Message message;

  /// The bubble's text colour.
  final Color color;

  /// Stops the upload, while it can be stopped.
  final VoidCallback? onCancel;

  @override
  ConsumerState<ChatFileTile> createState() => _ChatFileTileState();
}

class _ChatFileTileState extends ConsumerState<ChatFileTile> {
  bool _opening = false;
  double? _downloadProgress;

  String get _name =>
      widget.message.fileName ??
      AppLocalizations.of(context)!.chat_fileFallbackName;

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final color = widget.color;
    final sending = message.isSending;
    final details = chatFileDetails(message.fileName, message.fileSizeBytes);

    final Widget trailing;
    if (sending) {
      trailing = _Ring(
        progress: message.uploadProgress,
        color: color,
        onCancel: widget.onCancel,
        label: AppLocalizations.of(context)!.chat_statusSending,
      );
    } else if (_opening) {
      trailing = _Ring(
        progress: _downloadProgress,
        color: color,
        label: AppLocalizations.of(context)!.chat_fileOpening,
      );
    } else {
      trailing = Icon(
        Icons.open_in_new_rounded,
        size: 20,
        color: color.withValues(alpha: 0.7),
      );
    }

    return Semantics(
      button: !sending,
      label: '$_name. $details',
      hint: sending ? null : AppLocalizations.of(context)!.chat_fileOpensHint,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('chat-file-${message.clientMessageId}'),
        behavior: HitTestBehavior.opaque,
        onTap: sending || _opening ? null : _open,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200, maxWidth: 240),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChatFileBadge(fileName: message.fileName),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: color,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        details,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(width: 32, height: 32, child: Center(child: trailing)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open() async {
    final message = widget.message;
    final local = message.localMediaPath;
    String? path = local != null && File(local).existsSync() ? local : null;
    if (path == null) {
      final key = message.mediaKey;
      if (key == null) return _unavailable();
      setState(() {
        _opening = true;
        _downloadProgress = null;
      });
      try {
        path = await ref
            .read(chatPosterPrewarmerProvider)
            .cachedOrDownloadFile(
              key,
              onProgress: (value) {
                if (mounted) setState(() => _downloadProgress = value);
              },
            );
      } catch (_) {
        path = null;
      } finally {
        if (mounted) setState(() => _opening = false);
      }
      if (!mounted) return;
      if (path == null) {
        _snack(AppLocalizations.of(context)!.chat_fileDownloadFailed);
        return;
      }
    }
    final String named;
    try {
      named = await _namedCopy(path, message.clientMessageId, _name);
    } catch (_) {
      return _unavailable();
    }
    if (!mounted) return;
    await openChatFile(context, path: named, name: _name);
  }

  void _unavailable() => _snack(AppLocalizations.of(context)!.chat_fileGone);

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

/// The file under the name it was sent with, so the viewer, the share sheet
/// and "Save to Files" show that name and not a storage key. A temporary
/// copy, refreshed on every open.
Future<String> _namedCopy(String source, String id, String name) async {
  final root = await getTemporaryDirectory();
  final dir = Directory(p.join(root.path, 'chat_files', id));
  await dir.create(recursive: true);
  final target = p.join(dir.path, name);
  if (p.equals(source, target)) return target;
  await File(source).copy(target);
  return target;
}

/// Opens a shared file. iOS shows it in the app (its web view reads PDF,
/// Office documents, text and CSV), with Share for "Save to Files" or
/// another app. Android has no such reader, so it goes straight to the
/// share sheet's "Open with".
Future<void> openChatFile(
  BuildContext context, {
  required String path,
  required String name,
}) async {
  if (Platform.isIOS) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => ChatFileViewerScreen(path: path, name: name),
      ),
    );
    return;
  }
  await shareChatFile(context, path);
}

Future<void> shareChatFile(BuildContext context, String path) async {
  final box = context.findRenderObject() as RenderBox?;
  await Share.shareXFiles(
    [XFile(path)],
    sharePositionOrigin:
        box == null ? null : box.localToGlobal(Offset.zero) & box.size,
  );
}

/// A shared file, full screen, with Share.
class ChatFileViewerScreen extends StatefulWidget {
  const ChatFileViewerScreen({
    super.key,
    required this.path,
    required this.name,
  });

  final String path;
  final String name;

  @override
  State<ChatFileViewerScreen> createState() => _ChatFileViewerScreenState();
}

class _ChatFileViewerScreenState extends State<ChatFileViewerScreen> {
  late final WebViewController _controller =
      WebViewController()..loadFile(widget.path);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CircleAppBar(
        leading: const CircleCloseButton(),
        title: Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Builder(
            builder:
                (context) => CircleIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: AppLocalizations.of(context)!.chat_share,
                  onPressed: () => shareChatFile(context, widget.path),
                ),
          ),
        ],
      ),
      body: SafeArea(top: false, child: WebViewWidget(controller: _controller)),
    );
  }
}

/// A ring with an optional stop in its centre.
class _Ring extends StatelessWidget {
  const _Ring({
    required this.progress,
    required this.color,
    required this.label,
    this.onCancel,
  });

  final double? progress;
  final Color color;
  final String label;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final ring = SizedBox(
      width: 26,
      height: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2.5,
              color: color,
              backgroundColor: color.withValues(alpha: 0.2),
            ),
          ),
          if (onCancel != null)
            Icon(Icons.close_rounded, size: 14, color: color),
        ],
      ),
    );
    if (onCancel == null) return Semantics(label: label, child: ring);
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.chat_stopSending,
      child: GestureDetector(
        key: const ValueKey('chat-file-cancel'),
        behavior: HitTestBehavior.opaque,
        onTap: onCancel,
        child: ring,
      ),
    );
  }
}

/// A document's type as a coloured badge ("PDF" on red): the file bubble
/// and the review before sending draw the same one. [scale] 1 is the
/// bubble's 40×48.
class ChatFileBadge extends StatelessWidget {
  const ChatFileBadge({super.key, required this.fileName, this.scale = 1});

  final String? fileName;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final kind = _FileKind.of(fileName);
    return Container(
      width: 40 * scale,
      height: 48 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: kind.color,
        borderRadius: BorderRadius.circular(8 * scale),
      ),
      child: Text(
        kind.badge,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11 * scale,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// The badge for a file's type: its short name and a colour people know
/// it by.
class _FileKind {
  const _FileKind(this.badge, this.color);

  final String badge;
  final Color color;

  static _FileKind of(String? name) {
    final extension =
        name == null
            ? ''
            : p.extension(name).replaceFirst('.', '').toLowerCase();
    return switch (extension) {
      'pdf' => const _FileKind('PDF', Color(0xFFD93025)),
      'doc' || 'docx' => const _FileKind('DOC', Color(0xFF2B579A)),
      'xls' || 'xlsx' => const _FileKind('XLS', Color(0xFF217346)),
      'csv' => const _FileKind('CSV', Color(0xFF217346)),
      'ppt' || 'pptx' => const _FileKind('PPT', Color(0xFFC43E1C)),
      'txt' => const _FileKind('TXT', Color(0xFF5F6368)),
      'rtf' => const _FileKind('RTF', Color(0xFF5F6368)),
      _ => const _FileKind('FILE', Color(0xFF5F6368)),
    };
  }
}
