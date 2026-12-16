import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/chat/presentation/widgets/chat_text_field.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The step between picking a card to send (a plan) and sending it, the
/// way a photo takes a caption (owner 2026-12-11): a sheet over the chat,
/// so the conversation stays in view, with the card as it will look and a
/// caption field. No title: the chat behind says where it goes; a drag down
/// or a tap outside puts it away. The keyboard is up on arrival and the
/// field's own send button sends, with or without a caption.
///
/// Returns the caption ('' for none) on send, or null when put away, which
/// cancels the send.
Future<String?> showChatCardCaptionSheet(
  BuildContext context, {
  required Widget Function(VoidCallback close) preview,
  String? hintText,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ChatCardCaptionSheet(preview: preview, hintText: hintText),
  );
}

/// The sheet inside [showChatCardCaptionSheet].
class ChatCardCaptionSheet extends StatefulWidget {
  const ChatCardCaptionSheet({
    super.key,
    required this.preview,
    this.hintText,
    this.onSend,
    this.onClose,
    this.focusNode,
    this.autofocus = true,
    this.ownSheet = true,
  });

  /// Inside another sheet (the plan picker's caption step, 2026-12-12):
  /// what send does with the caption, in place of closing with it.
  final ValueChanged<String>? onSend;

  /// What the card's close does, in place of closing the sheet.
  final VoidCallback? onClose;

  /// The field's focus, when the sheet around it decides when the keyboard
  /// comes up ([autofocus] false).
  final FocusNode? focusNode;
  final bool autofocus;

  /// False inside another sheet: that sheet keeps it clear of the keyboard
  /// and the home indicator.
  final bool ownSheet;

  /// The card as it will be sent, drawn in [ColorScheme.onSurface], at the
  /// sheet's full width; given the sheet's close for its own close button
  /// (owner 2026-12-11).
  final Widget Function(VoidCallback close) preview;

  /// The field's hint: "Add a caption", or "Add a note" for a place (send
  /// location 2026-12-11).
  final String? hintText;

  @override
  State<ChatCardCaptionSheet> createState() => _ChatCardCaptionSheetState();
}

class _ChatCardCaptionSheetState extends State<ChatCardCaptionSheet> {
  final _controller = TextEditingController();
  FocusNode? _ownFocus;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    // The keyboard comes up with the sheet: the next step is the caption.
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _send() {
    final caption = _controller.text.trim();
    final onSend = widget.onSend;
    if (onSend != null) {
      onSend(caption);
    } else {
      Navigator.of(context).pop(caption);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: widget.preview(
                    widget.onClose ?? () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: ChatTextField(
                controller: _controller,
                focusNode: _focusNode,
                hintText: widget.hintText ?? AppLocalizations.of(context)!.chat_addCaption,
                // Always live: the card is the message; the caption is
                // extra.
                sendWithoutText: true,
                onSend: _send,
              ),
            ),
          ],
        );
    if (!widget.ownSheet) return body;
    return Padding(
      // Rides on the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(top: false, child: body),
    );
  }
}
