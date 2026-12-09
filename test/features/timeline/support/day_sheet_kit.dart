// The day sheet reads its items from the month's togetherRangeProvider and
// its stories from the story gateway: these stand in for both, with no
// server, for tests that open it.
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show partnerNameProvider;
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../stories/support/ring_test_kit.dart';

/// The relationship the day sheet is opened for in these tests.
const daySheetRel = ringRel;

/// Overrides so the day sheet lists [items] (all months) for 'ama'.
List<Override> daySheetOverrides(List<TogetherItem> items) => [
  ...ringContainerOverrides(RingGateway()),
  togetherMeProvider.overrideWithValue('ama'),
  togetherRangeProvider.overrideWith((ref, a) async => items),
  partnerNameProvider.overrideWith((ref) async => 'Kofi'),
  coupleNameProvider.overrideWith((ref, id) async => null),
];
