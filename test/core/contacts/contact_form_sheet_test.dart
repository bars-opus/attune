// Contacts phase 1: the shared contact form (chat now, Planning later).
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_form_sheet.dart';
import 'package:attune/core/contacts/contact_picker.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePicker implements ContactPicker {
  _FakePicker(this.result);
  final ContactCard? result;
  int calls = 0;

  @override
  Future<ContactCard?> pick() async {
    calls++;
    return result;
  }
}

Widget _app(Widget child, {ContactPicker? picker}) => ProviderScope(
  overrides: [
    if (picker != null) contactPickerProvider.overrideWithValue(picker),
  ],
  child: ScreenUtilInit(
    designSize: ScreenUtilConfig.designSize,
    builder: (_, __) => MaterialApp(home: child),
  ),
);

/// Opens the sheet from a button and records what it returns.
Future<List<ContactCard?>> _open(
  WidgetTester tester, {
  ContactCard? initial,
  ContactPicker? picker,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final results = <ContactCard?>[];
  await tester.pumpWidget(
    _app(
      Scaffold(
        body: Builder(
          builder:
              (context) => TextButton(
                onPressed: () async {
                  results.add(
                    await showContactFormSheet(
                      context,
                      initial: initial,
                      title: 'Share a contact',
                      saveLabel: 'Send',
                    ),
                  );
                },
                child: const Text('open'),
              ),
        ),
      ),
      picker: picker,
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

/// Scrolls [finder] into view, then taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  testWidgets('Send stays off until there is a name and a way to reach them', (
    tester,
  ) async {
    final results = await _open(tester);

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(results, isEmpty, reason: 'nothing valid to send yet');

    await tester.enterText(_field('contact-form-name'), 'Kofi Mensah');
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(results, isEmpty, reason: 'still no phone or email');

    await tester.enterText(_field('contact-form-phone-0'), '12');
    await tester.pump();
    expect(
      find.text('Use only digits, spaces and + ( ) . - for a phone number.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(results, isEmpty, reason: 'two digits is not a number');

    await tester.enterText(_field('contact-form-phone-0'), '024 123 4567');
    await tester.enterText(_field('contact-form-role'), ' Caterer ');
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(results.single, isNotNull);
    expect(results.single!.toJson(), {
      'name': 'Kofi Mensah',
      'role': 'Caterer',
      'phones': ['024 123 4567'],
    });
  });

  testWidgets('a bad email says so and blocks Send', (tester) async {
    final results = await _open(
      tester,
      initial: const ContactCard(name: 'Ama', phones: ['024 123 4567']),
    );
    await tester.ensureVisible(_field('contact-form-email-0'));
    await tester.enterText(_field('contact-form-email-0'), 'ama at home');
    await tester.pump();
    expect(find.text('That does not look like an email address.'), findsOne);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(results, isEmpty);
  });

  testWidgets('rows add up to the limit and remove', (tester) async {
    await _open(tester);
    await _tap(tester, find.byKey(const ValueKey('contact-form-add-phone')));
    await _tap(tester, find.byKey(const ValueKey('contact-form-add-phone')));
    expect(find.byKey(const ValueKey('contact-form-phone-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-form-add-phone')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('contact-form-remove-phone-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('contact-form-phone-2')), findsNothing);
    expect(
      find.byKey(const ValueKey('contact-form-add-phone')),
      findsOneWidget,
    );

    await _tap(tester, find.byKey(const ValueKey('contact-form-add-email')));
    expect(find.byKey(const ValueKey('contact-form-email-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-form-add-email')), findsNothing);
  });

  testWidgets('Choose from my contacts fills the form to check', (
    tester,
  ) async {
    final picker = _FakePicker(
      const ContactCard(
        name: 'Esi Owusu',
        phones: ['+233 20 000 0000', '+233 27 111 1111'],
      ),
    );
    final results = await _open(tester, picker: picker);

    await tester.tap(find.byKey(const ValueKey('contact-form-pick')));
    await tester.pumpAndSettle();
    expect(picker.calls, 1);
    expect(find.text('Esi Owusu'), findsOneWidget);
    expect(find.text('+233 20 000 0000'), findsOneWidget);
    expect(find.text('+233 27 111 1111'), findsOneWidget);

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(results.single?.phones, ['+233 20 000 0000', '+233 27 111 1111']);
  });

  testWidgets('a picker put away changes nothing', (tester) async {
    final picker = _FakePicker(null);
    await _open(
      tester,
      picker: picker,
      initial: const ContactCard(name: 'Ama', phones: ['024 123 4567']),
    );
    await tester.tap(find.byKey(const ValueKey('contact-form-pick')));
    await tester.pumpAndSettle();
    expect(find.text('Ama'), findsOneWidget);
    expect(find.text('024 123 4567'), findsOneWidget);
  });

  testWidgets('a tap outside the fields puts the keyboard away; tap targets '
      'are labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);
    await tester.tap(_field('contact-form-name'));
    await tester.pump();
    expect(
      tester.testTextInput.isVisible ||
          FocusManager.instance.primaryFocus != null,
      isTrue,
    );
    await tester.tapAt(
      tester.getBottomRight(find.byType(ContactFormSheet)) - const Offset(8, 8),
    );
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.context?.widget is EditableText,
      isFalse,
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
