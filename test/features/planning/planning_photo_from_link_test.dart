// A photo from a link (owner 2026-12-07): a photo block (a Trips Cover)
// takes a picture from a web address as well as from the phone. The server
// fetches and stores it; the app sends the address and shows the result.
import 'package:attune/core/widgets/media/stacked_media_cards.dart';
import 'package:attune/features/planning/data/planning_media.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/photo_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _p = 'r1/e1';

Map<String, dynamic> _cover(List<String> paths, {int version = 1}) =>
    fakeBlockJson(
      id: 'ph',
      type: 'photo',
      payload: {'title': 'Cover', 'paths': paths},
      version: version,
    );

FakePlanningGateway _gateway(List<String> paths) => FakePlanningGateway({
  'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [_cover(paths)]),
});

Future<void> _paste(WidgetTester t, String url) async {
  await t.tap(find.text('Add from a link'));
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField).last, url);
  await t.pumpAndSettle();
  await t.tap(find.text('Save').last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a pasted link is sent, and the photo it gives joins the stack', (
    t,
  ) async {
    final media =
        FakePlanningMediaGateway()
          ..onPhotoLink = (_, __) => _cover(['$_p/link-1.jpg'], version: 2);
    await t.pumpWidget(planningTestApp(_gateway([]), _screen, media: media));
    await t.pumpAndSettle();
    expect(find.text('Add photos'), findsOneWidget);
    await _paste(t, 'www.pinterest.com/pin/123');
    expect(media.photoLinks, [
      ('ph', 'https://www.pinterest.com/pin/123'),
    ], reason: 'normalized as the Link block does');
    expect(
      t.widget<StackedMediaCards>(find.byType(StackedMediaCards)).itemCount,
      1,
    );
    expect(
      media.uploads,
      isEmpty,
      reason: 'the server stores it, not the phone',
    );
  });

  testWidgets('no picture at that link: says so, nothing added', (t) async {
    final media =
        FakePlanningMediaGateway()
          ..onPhotoLink = (_, __) => const PlanningPhotoLinkFailed('no_image');
    await t.pumpWidget(planningTestApp(_gateway([]), _screen, media: media));
    await t.pumpAndSettle();
    await _paste(t, 'https://a.example/page');
    expect(find.text(planningPhotoLinkMessage(AppLocalizationsEn(), 'no_image')), findsOneWidget);
    expect(find.byType(StackedMediaCards), findsNothing);
    expect(
      find.text('Add from a link'),
      findsOneWidget,
      reason: 'ready to try another',
    );
  });

  testWidgets('a full block offers neither way to add', (t) async {
    await t.pumpWidget(
      planningTestApp(
        _gateway([for (var i = 0; i < 10; i++) '$_p/$i.jpg']),
        _screen,
        media: FakePlanningMediaGateway(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Add photos'), findsNothing);
    expect(find.text('Add from a link'), findsNothing);
  });

  test('every failure reads as something to do', () {
    expect(planningPhotoLinkMessage(AppLocalizationsEn(), 'limit_reached'), contains('10'));
    expect(planningPhotoLinkMessage(AppLocalizationsEn(), 'rate_limited'), contains('minute'));
    expect(planningPhotoLinkMessage(AppLocalizationsEn(), 'too_large'), contains('too big'));
    expect(planningPhotoLinkMessage(AppLocalizationsEn(), 'not_found'), contains('removed'));
    expect(
      planningPhotoLinkMessage(AppLocalizationsEn(), 'still_working'),
      contains('appear here'),
      reason: 'a timeout must not invite a retry that adds it twice',
    );
    expect(
      planningPhotoLinkMessage(AppLocalizationsEn(), 'no_image'),
      contains("Couldn't find a picture"),
    );
    // Not the link's fault: no hunt for another address.
    for (final code in ['failed', 'internal', 'unexpected']) {
      expect(
        planningPhotoLinkMessage(AppLocalizationsEn(), code),
        allOf(contains('Try again'), isNot(contains('address'))),
        reason: code,
      );
    }
  });
}
