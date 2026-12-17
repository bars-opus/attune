import '../../helpers/manual_text.dart';
// Spec 3b (R3b-7; 05 D.3 #1): the delete-account confirm and the manual say
// what deletion actually does to a shared space.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the confirm says the shared space ends and what leaves it', () {
    // The confirm text lives in the English ARB (settings_deleteDialogMessage).
    final src = File('lib/i10n/app_en.arb').readAsStringSync();
    expect(src, contains("If you're in a shared space, it ends; your messages, photos and game answers are removed from it."));
    // Not everyone deleting an account is in one (final review M-4).
    expect(src, isNot(contains("'Your shared space ends; ")));
    expect(src, isNot(contains('Anything you shared with a partner is anonymised')));
  });

  test('the manual explains deletion and the 12-month rule', () {
    final src = manualSource('lib/app/documentations/user_manual/data/about_attune_docs.dart');
    expect(src, contains("id: 'faq_about_delete_account'"));
    expect(src, contains('What happens to my data if I delete my account?'));
    expect(src, contains('12 months after it closes'));
  });
}
