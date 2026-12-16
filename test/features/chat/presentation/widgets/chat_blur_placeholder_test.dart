// Owner 2026-12-12: a picture not yet on this phone waits on a soft blur of
// its own colours (BlurHash), not a grey box or a shimmer.
import 'package:attune/features/chat/presentation/widgets/chat_blur_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

const _hash = 'LEHV6nWB2yk8pyo0adR*.7kCMdnj';

Future<void> _pump(WidgetTester tester, String? hash) => tester.pumpWidget(
  MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Center(
      child: SizedBox.square(
        dimension: 220,
        child: ChatBlurPlaceholder(
          blurHash: hash,
          fallback: const ColoredBox(
            key: ValueKey('fallback'),
            color: Colors.grey,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('with a code: the blur fills the tile, over the plain fill', (
    tester,
  ) async {
    await _pump(tester, _hash);

    final blur = find.byKey(const ValueKey('chat-blur-preview'));
    expect(blur, findsOneWidget);
    final image = tester.widget<Image>(blur);
    expect(image.image, isA<MemoryImage>());
    expect(image.fit, BoxFit.cover);
    expect(tester.getSize(blur), const Size(220, 220));
    // The plain fill sits under it for the frame the blur takes to decode.
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
  });

  testWidgets('without a code, or a bad one: the plain fill only', (
    tester,
  ) async {
    await _pump(tester, null);
    expect(find.byKey(const ValueKey('chat-blur-preview')), findsNothing);
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);

    await _pump(tester, 'not a code');
    expect(find.byKey(const ValueKey('chat-blur-preview')), findsNothing);
  });
}
