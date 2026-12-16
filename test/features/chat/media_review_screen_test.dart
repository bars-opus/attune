import 'package:attune/features/chat/domain/services/chat_file_picker.dart';
import 'package:attune/features/chat/domain/services/chat_image_picker.dart';
import 'package:attune/features/chat/presentation/screens/media_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  group('isVideoPick', () {
    test('reads the mime type first', () {
      expect(
        ChatImagePicker.isVideoPick(XFile('/a/b.jpg', mimeType: 'video/mp4')),
        isTrue,
      );
      expect(
        ChatImagePicker.isVideoPick(XFile('/a/b.mov', mimeType: 'image/heic')),
        isFalse,
      );
    });

    test('falls back to the extension', () {
      expect(ChatImagePicker.isVideoPick(XFile('/a/clip.MOV')), isTrue);
      expect(ChatImagePicker.isVideoPick(XFile('/a/clip.mp4')), isTrue);
      expect(ChatImagePicker.isVideoPick(XFile('/a/photo.heic')), isFalse);
    });
  });

  group('MediaReviewScreen', () {
    testWidgets('sends the items left, in order, with the caption', (
      tester,
    ) async {
      MediaReviewResult? sent;
      await tester.pumpWidget(
        ProviderScope(
          child: withScreenUtil(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () async {
                        sent = await Navigator.of(
                          context,
                        ).push<MediaReviewResult>(
                          MaterialPageRoute(
                            builder:
                                (_) => const MediaReviewScreen(
                                  items: [
                                    ReviewedMedia.photo('/none/one.jpg'),
                                    ReviewedMedia.photo('/none/two.jpg'),
                                    ReviewedMedia.photo('/none/three.jpg'),
                                  ],
                                ),
                          ),
                        );
                      },
                      child: const Text('open'),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 3'), findsOneWidget);
      // Take the first one out.
      await tester.tap(find.byKey(const ValueKey('media-review-remove')));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Sunday');
      await tester.tap(find.byKey(const ValueKey('media-review-send')));
      await tester.pumpAndSettle();

      expect(find.byType(MediaReviewScreen), findsNothing);
      expect(sent, isNotNull);
      expect(sent!.items.map((item) => item.path), [
        '/none/two.jpg',
        '/none/three.jpg',
      ]);
      expect(sent!.caption, 'Sunday');
    });

    testWidgets('taking the last item out closes it with nothing to send', (
      tester,
    ) async {
      var closed = false;
      MediaReviewResult? sent;
      await tester.pumpWidget(
        ProviderScope(
          child: withScreenUtil(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () async {
                        sent = await Navigator.of(
                          context,
                        ).push<MediaReviewResult>(
                          MaterialPageRoute(
                            builder:
                                (_) => const MediaReviewScreen(
                                  items: [ReviewedMedia.photo('/none/one.jpg')],
                                ),
                          ),
                        );
                        closed = true;
                      },
                      child: const Text('open'),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('media-review-remove')));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(sent, isNull);
      // The screen it was opened from is still there.
      expect(find.text('open'), findsOneWidget);
    });
  
    // Owner 2026-12-12: documents are reviewed the way photos are: each
    // shown by name, any taken out, a caption added or skipped, then sent.
    testWidgets('documents show their name, can be taken out, and send with '
        'a caption or none', (tester) async {
      MediaReviewResult? sent;
      const lease = ChatPickedFile(
        path: '/none/doc_1.pdf',
        name: 'Lease.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 2048,
      );
      const budget = ChatPickedFile(
        path: '/none/doc_2.xlsx',
        name: 'Budget.xlsx',
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        sizeBytes: 3 * 1024 * 1024,
      );
      await tester.pumpWidget(
        ProviderScope(
          child: withScreenUtil(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () async {
                        sent = await Navigator.of(
                          context,
                        ).push<MediaReviewResult>(
                          MaterialPageRoute(
                            builder:
                                (_) => MediaReviewScreen(
                                  items: [
                                    ReviewedMedia.document(lease),
                                    ReviewedMedia.document(budget),
                                  ],
                                ),
                          ),
                        );
                      },
                      child: const Text('open'),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 2'), findsOneWidget);
      expect(find.text('Lease.pdf'), findsOneWidget);
      expect(find.text('PDF · 2 KB'), findsOneWidget);
      expect(find.byTooltip('Remove this document'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('media-review-remove')));
      await tester.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      expect(find.text('Budget.xlsx'), findsOneWidget);

      // No caption: Send is the skip.
      await tester.tap(find.byKey(const ValueKey('media-review-send')));
      await tester.pumpAndSettle();

      expect(sent!.items.single.document, budget);
      expect(sent!.items.single.isDocument, isTrue);
      expect(sent!.caption, '');
    });
});
}
