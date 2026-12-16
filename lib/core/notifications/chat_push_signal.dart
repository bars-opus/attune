import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts the chat-message pushes the push SDK has handed to Dart (shown in
/// the foreground, or tapped).
///
/// A push is a second road to this phone, apart from the realtime socket:
/// the socket can be mid-reconnect, or have missed the frame, when the push
/// lands. Core only raises the count; the chat feature listens and refetches
/// what it shows (the conversations list). The number means nothing.
final chatPushReceivedProvider = StateProvider<int>((ref) => 0);
