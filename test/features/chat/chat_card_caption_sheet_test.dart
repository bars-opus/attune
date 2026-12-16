// The caption step after picking a plan to send (owner 2026-12-11): a sheet
// over the chat with the card as it will look and a caption field. The
// keyboard is up on arrival, the field's send button sends with or without
// a caption, and putting the sheet away sends nothing.
import 'package:attune/features/chat/presentation/widgets/chat_card_caption_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Future<String? Function()> _open(WidgetTester tester) async {
  String? result = 'not popped';
  await tester.pumpWidget(
    ProviderScope(
      child: withScreenUtil(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => Column(
                    children: [
                      const Text('The chat behind'),
                      TextButton(
                        onPressed: () async {
                          result = await showChatCardCaptionSheet(
                            context,
                            preview:
                                (close) => Row(
                                  children: [
                                    const Text('Trip to Accra'),
                                    IconButton(
                                      tooltip: 'Close',
                                      onPressed: close,
                                      icon: const Icon(Icons.close),
                                    ),
                                  ],
                                ),
                          );
                        },
                        child: const Text('open'),
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return () => result;
}

void main() {
  testWidgets('a sheet over the chat, keyboard up, sends the trimmed caption', (
    tester,
  ) async {
    final result = await _open(tester);

    // No title: the chat behind says where it goes.
    expect(find.text('Send to chat'), findsNothing);
    expect(find.text('Trip to Accra'), findsOneWidget);
    // The chat stays in view behind the sheet.
    expect(find.text('The chat behind'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus, isTrue);
    expect(find.text('Send'), findsNothing);

    await tester.enterText(find.byType(TextField), '  Shall we book this?  ');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(result(), 'Shall we book this?');
  });

  testWidgets('send with no caption sends the card alone', (tester) async {
    final result = await _open(tester);

    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(result(), '');
  });

  testWidgets("the card's close puts it away, sending nothing", (tester) async {
    final result = await _open(tester);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(result(), isNull);
  });

  testWidgets('putting it away sends nothing', (tester) async {
    final result = await _open(tester);

    // A tap on the chat above the sheet.
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(result(), isNull);
  });
}
