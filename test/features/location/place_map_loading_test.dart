// Owner 2026-12-12: no shimmer while a picture loads in the chat. The place
// map waits on the same calm fill as a photo.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  testWidgets('a place map loading shows a calm fill, not a shimmer', (
    tester,
  ) async {
    late Widget waiting;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: Consumer(
            builder: (context, ref, _) {
              final map =
                  ref.read(placeMapImageBuilderProvider)(context, 'u', 'k')
                      as CachedNetworkImage;
              waiting = map.placeholder!(context, 'u');
              return SizedBox.square(dimension: 100, child: waiting);
            },
          ),
        ),
      ),
    );

    expect(find.byType(SchimmerSkeleton), findsNothing);
    expect(find.byKey(const ValueKey('place-map-loading')), findsOneWidget);
  });
}
