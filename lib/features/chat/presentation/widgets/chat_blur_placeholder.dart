import 'package:attune/features/chat/domain/services/chat_blurhash.dart';
import 'package:flutter/material.dart';

/// What a chat picture shows while it loads (owner 2026-12-12): a soft blur
/// of its own colours when the message carries its BlurHash, otherwise
/// [fallback], the plain fill. Never a shimmer.
///
/// The blur is a tiny decoded picture stretched over the tile; the scaling
/// smooths it. [fallback] stays under it for the frame it takes to decode.
class ChatBlurPlaceholder extends StatelessWidget {
  const ChatBlurPlaceholder({
    super.key,
    required this.blurHash,
    required this.fallback,
  });

  final String? blurHash;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final hash = blurHash;
    final preview = hash == null ? null : ChatBlurhash.preview(hash);
    if (preview == null) return fallback;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        fallback,
        Positioned.fill(
          child: ExcludeSemantics(
            child: Image(
              key: const ValueKey('chat-blur-preview'),
              image: preview,
              fit: BoxFit.cover,
              // Smooth upscaling is what turns 32 px into a soft blur.
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              errorBuilder:
                  (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}
