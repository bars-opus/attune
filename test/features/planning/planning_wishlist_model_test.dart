// Planning workspace Round 2, Task 7: wishlist models, the repository's
// wish RPCs and the controller's wish actions.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> wishJson({
  String id = 'w1',
  String text = 'Scarf',
  String? owner = 'u-b',
  bool claimedByMe = false,
  String? givenAt,
  int? amount = 5000,
  String? url,
  int version = 1,
  bool gotSelf = false,
}) => {
  ...fakeItemJson(id: id, text: text, version: version),
  'amount_minor': amount,
  'currency': 'GHS',
  'url': url,
  'link_preview': null,
  'wish_owner': owner,
  'wish_given_at': givenAt,
  'claimed_by_me': claimedByMe,
  'wish_got_self': gotSelf,
};

Map<String, dynamic> wishlistBlockJson({
  List<Map<String, dynamic>> items = const [],
  List<Map<String, dynamic>> ideas = const [],
  List<Map<String, dynamic>> notices = const [],
  int gifts = 0,
}) => {
  ...fakeBlockJson(id: 'wl', type: 'wishlist', payload: {'title': 'Wishlist'}, items: items),
  'ideas': ideas,
  'wish_notices': notices,
  'computed': {'currency': 'GHS', 'gifts_minor': gifts},
};

Map<String, dynamic> ideaJson({String id = 'd1', String text = 'Perfume', int version = 1}) => {
  'id': id, 'text': text, 'url': null, 'amount_minor': 3000, 'notes': 'Blue bottle',
  'from_wish': false, 'version': version, 'created_at': '2026-12-05T09:00:00Z',
};

void main() {
  group('models', () {
    test('a wish item carries the wish fields', () {
      final i = PlanningItem.fromJson({
        ...wishJson(url: 'https://shop.example/s', givenAt: '2026-12-05T10:00:00Z', claimedByMe: true),
        'link_preview': {'status': 'ok', 'title': 'Blue scarf', 'image_path': 'r/e/p.jpg'},
      });
      expect(i.url, 'https://shop.example/s');
      expect(i.linkPreview?.title, 'Blue scarf');
      expect(i.linkPreview?.imagePath, 'r/e/p.jpg');
      expect(i.wishOwner, 'u-b');
      expect(i.wishGivenAt, DateTime.parse('2026-12-05T10:00:00Z'));
      expect(i.claimedByMe, isTrue);
    });

    // "I got it" (owner 2026-12-07).
    test('a wish the wisher got carries wish_got_self, through every copy', () {
      final i = PlanningItem.fromJson(wishJson(givenAt: '2026-12-05T10:00:00Z', gotSelf: true));
      expect(i.wishGotSelf, isTrue);
      expect(i.withVotes(const []).wishGotSelf, isTrue);
      expect(i.withLike(likedByMe: true, matched: false).wishGotSelf, isTrue);
      expect(i.copyWith(text: 'x').wishGotSelf, isTrue);
      final undone = i.copyWith(wishGotSelf: false, clearGiven: true);
      expect(undone.wishGotSelf, isFalse);
      expect(undone.wishGivenAt, isNull);
      expect(PlanningItem.fromJson(fakeItemJson(id: 'i1')).wishGotSelf, isFalse);
    });

    test("a notice says why: removed, or got (old rows read as removed)", () {
      expect(PlanningWishNotice.fromJson({'id': 'n', 'text': 'Hat', 'kind': 'got'}).got, isTrue);
      expect(PlanningWishNotice.fromJson({'id': 'n', 'text': 'Hat', 'kind': 'removed'}).got, isFalse);
      expect(PlanningWishNotice.fromJson({'id': 'n', 'text': 'Hat'}).got, isFalse);
    });

    test('missing wish fields default', () {
      final i = PlanningItem.fromJson(fakeItemJson(id: 'i1'));
      expect(i.url, isNull);
      expect(i.linkPreview, isNull);
      expect(i.wishOwner, isNull);
      expect(i.wishGivenAt, isNull);
      expect(i.claimedByMe, isFalse);
    });

    test('a wishlist block carries ideas, notices and the gifts total', () {
      final b = PlanningBlock.fromJson(wishlistBlockJson(
        ideas: [ideaJson()],
        notices: [{'id': 'n1', 'wisher': 'u-b', 'text': 'Hat', 'created_at': '2026-12-05T09:00:00Z'}],
        gifts: 7000,
      ));
      expect(b.type, PlanningBlockType.wishlist);
      expect(b.ideas.single.text, 'Perfume');
      expect(b.ideas.single.amountMinor, 3000);
      expect(b.ideas.single.notes, 'Blue bottle');
      expect(b.ideas.single.fromWish, isFalse);
      expect(b.wishNotices.single.wisher, 'u-b');
      expect(b.wishNotices.single.text, 'Hat');
      expect(b.giftsMinor, 7000);
      expect(planningBlockTypeToWire(PlanningBlockType.wishlist), 'wishlist');
    });

    test('a budget that follows a wishlist says so', () {
      final c = PlanningBudgetComputed.fromJson({'spent_minor': 7000, 'source': 'wishlist', 'source_block_id': 'wl'});
      expect(c.source, PlanningBudgetSource.wishlist);
      expect(PlanningEntryController.isBudgetSource(PlanningBlock.fromJson(wishlistBlockJson())), isTrue);
    });
  });

  group('repository', () {
    test('sends the exact params for every wish RPC', () async {
      final g = FakePlanningGateway({
        'save_planning_wish': (_) => wishJson(),
        'set_planning_wish_owner': (_) => wishJson(),
        'delete_planning_wish': (_) => {'deleted': true},
        'claim_planning_wish': (_) => wishJson(claimedByMe: true),
        'give_planning_wish': (_) => wishJson(claimedByMe: true, givenAt: '2026-12-05T10:00:00Z'),
        'save_planning_wish_idea': (_) => ideaJson(),
        'delete_planning_wish_idea': (_) => {'deleted': true},
        'dismiss_planning_wish_notice': (_) => {'dismissed': true},
      });
      final r = PlanningRepository(g);
      await r.saveWish(id: 'w1', blockId: 'wl', fields: {'text': 'Scarf'}, afterId: 'w0');
      await r.setWishOwner('w1', 2, 'u-a');
      await r.deleteWish('w1');
      expect((await r.claimWish('w1', true)).claimedByMe, isTrue);
      expect((await r.giveWish('w1')).wishGivenAt, isNotNull);
      expect((await r.saveWishIdea(id: 'd1', blockId: 'wl', version: 1, fields: {'notes': 'x'})).text, 'Perfume');
      await r.deleteWishIdea('d1');
      await r.dismissWishNotice('n1');
      expect(g.callsTo('save_planning_wish').single,
          {'p_id': 'w1', 'p_block_id': 'wl', 'p_version': null, 'p_fields': {'text': 'Scarf'}, 'p_after_id': 'w0'});
      expect(g.callsTo('set_planning_wish_owner').single, {'p_id': 'w1', 'p_version': 2, 'p_owner': 'u-a'});
      expect(g.callsTo('delete_planning_wish').single, {'p_id': 'w1'});
      expect(g.callsTo('claim_planning_wish').single, {'p_id': 'w1', 'p_on': true});
      expect(g.callsTo('give_planning_wish').single, {'p_id': 'w1'});
      expect(g.callsTo('save_planning_wish_idea').single,
          {'p_id': 'd1', 'p_block_id': 'wl', 'p_version': 1, 'p_fields': {'notes': 'x'}});
      expect(g.callsTo('delete_planning_wish_idea').single, {'p_id': 'd1'});
      expect(g.callsTo('dismiss_planning_wish_notice').single, {'p_id': 'n1'});
    });
  });

  group('controller', () {
    const args = (relationshipId: 'r1', entryId: 'e1');
    late FakePlanningGateway g;
    late FakePlanningMediaGateway media;
    late ProviderContainer c;

    Future<PlanningEntryController> ready() async {
      await c.read(planningEntryProvider(args).future);
      return c.read(planningEntryProvider(args).notifier);
    }

    PlanningBlock block() => c.read(planningEntryProvider(args)).requireValue.blocks.single;

    setUp(() {
      g = FakePlanningGateway({
        'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'wishlist', blocks: [
              wishlistBlockJson(items: [wishJson()], ideas: [ideaJson()],
                  notices: [{'id': 'n1', 'wisher': 'u-b', 'text': 'Hat', 'created_at': '2026-12-05T09:00:00Z'}]),
            ]),
      });
      media = FakePlanningMediaGateway();
      c = ProviderContainer(overrides: planningOverrides(g, media: media));
      addTearDown(c.dispose);
      c.listen(planningEntryProvider(args), (_, __) {});
    });

    test('claimWish is optimistic and rolls back on refusal', () async {
      final ctl = await ready();
      g.handlers['claim_planning_wish'] =
          (_) => throw const PostgrestException(message: 'planning:invalid_input', code: 'P0001');
      final f = ctl.claimWish('wl', block().items.single, true);
      expect(block().items.single.claimedByMe, isTrue);
      await expectLater(f, throwsA(anything));
      expect(block().items.single.claimedByMe, isFalse);
    });

    test('claimWish keeps the server row', () async {
      final ctl = await ready();
      g.handlers['claim_planning_wish'] = (_) => wishJson(claimedByMe: true);
      await ctl.claimWish('wl', block().items.single, true);
      expect(block().items.single.claimedByMe, isTrue);
    });

    // "I got it" (owner 2026-12-07).
    test('setWishGot sends the call, shows Got it at once, keeps the server row', () async {
      final ctl = await ready();
      g.handlers['set_planning_wish_got'] =
          (p) => wishJson(givenAt: p['p_on'] == true ? '2026-12-07T10:00:00Z' : null, gotSelf: p['p_on'] == true);
      final f = ctl.setWishGot('wl', block().items.single, true);
      expect(block().items.single.wishGotSelf, isTrue, reason: 'optimistic');
      expect(block().items.single.wishGivenAt, isNotNull);
      await f;
      expect(g.callsTo('set_planning_wish_got').single, {'p_id': 'w1', 'p_on': true});
      await ctl.setWishGot('wl', block().items.single, false);
      expect(block().items.single.wishGotSelf, isFalse);
      expect(block().items.single.wishGivenAt, isNull);
    });

    test('setWishGot rolls back on refusal (a gift already given)', () async {
      final ctl = await ready();
      g.handlers['set_planning_wish_got'] =
          (_) => throw const PostgrestException(message: 'planning:invalid_input', code: 'P0001');
      final f = ctl.setWishGot('wl', block().items.single, true);
      await expectLater(f, throwsA(anything));
      expect(block().items.single.wishGotSelf, isFalse);
      expect(block().items.single.wishGivenAt, isNull);
    });

    test('deleteWish removes the row', () async {
      final ctl = await ready();
      g.handlers['delete_planning_wish'] = (_) => {'deleted': true};
      await ctl.deleteWish('wl', block().items.single);
      expect(block().items, isEmpty);
    });

    test('saveWish with an address asks for its preview', () async {
      final ctl = await ready();
      g.handlers['save_planning_wish'] = (p) => wishJson(id: p['p_id'] as String, url: 'https://shop.example/h', owner: 'u-a');
      final saved = await ctl.saveWish('wl', id: 'w2', fields: {'text': 'Hat', 'url': 'https://shop.example/h'});
      expect(block().items.map((i) => i.id), ['w1', 'w2']);
      expect(media.wishPreviewRequests, [saved.id]);
    });

    test('ideas: save adds, delete removes, notice dismiss removes', () async {
      final ctl = await ready();
      g.handlers['save_planning_wish_idea'] = (p) => ideaJson(id: p['p_id'] as String, text: 'Candle');
      g.handlers['delete_planning_wish_idea'] = (_) => {'deleted': true};
      g.handlers['dismiss_planning_wish_notice'] = (_) => {'dismissed': true};
      await ctl.saveWishIdea('wl', id: 'd2', fields: {'text': 'Candle'});
      expect(block().ideas.map((d) => d.text), ['Perfume', 'Candle']);
      await ctl.deleteWishIdea('wl', block().ideas.first);
      expect(block().ideas.map((d) => d.id), ['d2']);
      await ctl.dismissWishNotice('wl', 'n1');
      expect(block().wishNotices, isEmpty);
    });
  });
}
