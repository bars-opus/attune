// Contacts final review (2026-12-11) fixes in lib/core/contacts:
// M-1 WhatsApp only for an international number, M-2 a "+" after leading
// spaces or "(" is kept, M-3 the .vcf folder never outlives the share and
// sign-out clears every one.
import 'dart:io';

import 'package:attune/core/contacts/contact_actions_sheet.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_card_files.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('M-2: dialable keeps a leading +', () {
    test('after spaces or an opening bracket', () {
      expect(
        ContactLinks.call('(+233) 24 123 4567').toString(),
        'tel:+233241234567',
      );
      expect(
        ContactLinks.call('  +233 24 123 4567').toString(),
        'tel:+233241234567',
      );
      expect(
        ContactLinks.text(' ( +233 24 123 4567').toString(),
        'sms:+233241234567',
      );
    });

    test('a local number stays local', () {
      expect(ContactLinks.call('024 123 4567').toString(), 'tel:0241234567');
      expect(ContactLinks.call('(024) 123 4567').toString(), 'tel:0241234567');
    });
  });

  group('M-1: WhatsApp only for an international number', () {
    test('a + or 00 number gets a wa.me link with no leading 00', () {
      expect(
        ContactLinks.whatsApp('+233 24 123 4567').toString(),
        'https://wa.me/233241234567',
      );
      expect(
        ContactLinks.whatsApp('00233 24 123 4567').toString(),
        'https://wa.me/233241234567',
      );
      expect(
        ContactLinks.whatsApp(' (+233) 24 123 4567').toString(),
        'https://wa.me/233241234567',
      );
      expect(
        ContactLinks.whatsApp('(00233) 24 123 4567').toString(),
        'https://wa.me/233241234567',
      );
    });

    test('a local number has none', () {
      expect(ContactLinks.whatsApp('024 123 4567'), isNull);
      expect(ContactLinks.whatsApp('0 024 123 4567'), isNull);
    });

    testWidgets('the sheet offers WhatsApp only for the international number', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: ScreenUtilConfig.designSize,
          builder:
              (_, __) => const MaterialApp(
                home: Scaffold(
                  body: ContactActionsView(
                    card: ContactCard(
                      name: 'Kofi',
                      phones: ['024 123 4567', '+233 24 123 4567'],
                    ),
                  ),
                ),
              ),
        ),
      );
      expect(find.byKey(const ValueKey('contact-call-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('contact-whatsapp-0')), findsNothing);
      expect(find.byKey(const ValueKey('contact-whatsapp-1')), findsOneWidget);
    });
  });

  group('M-3: the .vcf files go', () {
    late Directory root;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('contact_cards_test');
    });
    tearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    Directory cards() =>
        Directory(p.join(root.path, ContactCardFiles.folderName));

    const card = ContactCard(name: 'Kofi Mensah', phones: ['024 123 4567']);

    test(
      'the file exists while sharing and its folder is gone after',
      () async {
        String? shared;
        await ContactCardFiles.shareVCard(
          card,
          root: root,
          share: (file) async {
            shared = file.path;
            expect(File(file.path).existsSync(), isTrue);
            expect(File(file.path).readAsStringSync(), contains('Kofi Mensah'));
          },
        );
        expect(shared, isNotNull);
        expect(File(shared!).parent.existsSync(), isFalse);
        expect(cards().listSync(), isEmpty);
      },
    );

    test('a failed share still removes the folder', () async {
      await expectLater(
        ContactCardFiles.shareVCard(
          card,
          root: root,
          share: (_) async => throw StateError('share failed'),
        ),
        throwsStateError,
      );
      expect(cards().listSync(), isEmpty);
    });

    test(
      'the sign-out wipe removes every contact_cards folder, only it',
      () async {
        final left = File(p.join(cards().path, 'x', 'Kofi.vcf'))
          ..createSync(recursive: true);
        final other = File(p.join(root.path, 'other.txt'))..createSync();
        await ContactCardFiles.wipe(root: root);
        expect(left.existsSync(), isFalse);
        expect(cards().existsSync(), isFalse);
        expect(other.existsSync(), isTrue);
        // Nothing there is fine too.
        await ContactCardFiles.wipe(root: root);
      },
    );
  });
}
