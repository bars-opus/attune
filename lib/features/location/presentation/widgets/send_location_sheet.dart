import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/location/models/parsed_address.dart';
import 'package:attune/core/widgets/app_tabs.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_text_button.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/chat/presentation/widgets/chat_card_caption_sheet.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/features/location/data/send_location_services.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:attune/features/location/presentation/map/send_location_map.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/place_send_preview.dart';
import 'package:attune/home/widgets/tabs_with_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the picker hands back after a place was sent (a photo added to it
/// went in the same message, owner 2026-12-12). Or that a live share started (send location phase 2, ShareLiveLocationRow),
/// or a request was sent (phase 3, RequestLocationRow).
@immutable
class SendLocationResult {
  const SendLocationResult({
    this.liveShareStarted = false,
    this.requestSent = false,
  });

  /// A live share started from the picker; its card is in the chat.
  final bool liveShareStarted;

  /// A location request was sent from the picker; its card is in the chat.
  final bool requestSent;
}

/// Opens the location picker over the chat (Attach > Location). Returns
/// null when it was put away without sending.
///
/// [leadingRows] go under my location in the Precise location tab: "Share
/// live location" (phase 2, ShareLiveLocationRow, from the chat) and
/// "Request location" (phase 3).
Future<SendLocationResult?> showSendLocationSheet(
  BuildContext context, {
  required String relationshipId,
  List<Widget> leadingRows = const [],
}) {
  return showModalBottomSheet<SendLocationResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // The map takes its own pans; the close and a tap on the chat above
    // put the sheet away.
    enableDrag: false,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder:
        (_) => FractionallySizedBox(
          // Tall, with the chat still in view at the top.
          heightFactor: 0.9,
          // A tap outside the search field puts the keyboard away.
          child: DismissKeyboardOnTap(
            child: SendLocationSheet(
              relationshipId: relationshipId,
              leadingRows: leadingRows,
            ),
          ),
        ),
  );
}

/// The picker: search, a map with a fixed centre pin, and the list of
/// places (my location, the pin, nearby places, or search results).
/// Choosing one opens the note step; sending is always that explicit tap.
class SendLocationSheet extends ConsumerStatefulWidget {
  const SendLocationSheet({
    super.key,
    required this.relationshipId,
    this.leadingRows = const [],
  });

  final String relationshipId;

  /// Rows under my location in the Precise location tab (phase 2 and 3
  /// plug in here).
  final List<Widget> leadingRows;

  /// How much of the sheet's body the list takes at rest; the map shows
  /// above it with the pin at its centre.

  @override
  ConsumerState<SendLocationSheet> createState() => _SendLocationSheetState();
}

class _SendLocationSheetState extends ConsumerState<SendLocationSheet> {
  late final SendLocationServices _services = ref.read(
    sendLocationServicesProvider,
  );
  final _query = TextEditingController();
  final _photo = ValueNotifier<String?>(null);

  SendLocationMapController? _map;
  LocationAccess? _access;
  LocationFix? _fix;
  bool _locating = false;
  bool _fixFailed = false;

  /// The point under the pin when the map last came to rest.
  MapPoint? _pin;

  /// The person has moved the map themselves since the last recentre.
  bool _userMoved = false;

  List<NearbyPlace>? _nearby;
  bool _nearbyLoading = false;
  bool _nearbyFailed = false;
  MapPoint? _nearbyAt;
  Timer? _nearbyDebounce;

  Timer? _searchDebounce;
  List<ParsedAddress> _results = const [];
  bool _searching = false;
  bool _searchFailed = false;

  /// Resolving a choice (its address or coordinates) or sending it.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  @override
  void dispose() {
    _nearbyDebounce?.cancel();
    _searchDebounce?.cancel();
    _query.dispose();
    _photo.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- where

  /// Asks for "While using the app" if it was never decided, then finds me.
  Future<void> _start() async {
    LocationAccess access;
    try {
      access = await _services.requestAccess();
    } catch (_) {
      access = LocationAccess.denied;
    }
    if (!mounted) return;
    setState(() => _access = access);
    if (access == LocationAccess.granted) await _locate();
  }

  Future<void> _refresh() async {
    if (_locating) return;
    LocationAccess access;
    try {
      access = await _services.access();
    } catch (_) {
      access = LocationAccess.denied;
    }
    if (!mounted) return;
    setState(() => _access = access);
    if (access == LocationAccess.granted) await _locate();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _fixFailed = false;
    });
    LocationFix? fix;
    try {
      fix = await _services.currentFix();
    } catch (_) {
      fix = null;
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (fix == null) {
        _fixFailed = true;
        return;
      }
      _fix = fix;
      // A fresh fix puts the pin back on me.
      _pin = fix.point;
      _userMoved = false;
    });
    if (fix == null) return;
    unawaited(_map?.moveTo(fix.point, animate: false));
    _loadNearby(fix.point, now: true);
  }

  void _recentre() {
    final fix = _fix;
    if (fix == null) return;
    setState(() {
      _pin = fix.point;
      _userMoved = false;
    });
    unawaited(_map?.moveTo(fix.point));
    _loadNearby(fix.point);
  }

  /// "Send this location" in place of "Send your current location": the
  /// pin was moved away from me, or I have no fix and moved the map.
  bool get _offMyPosition {
    final pin = _pin;
    if (pin == null || !_userMoved) return false;
    final fix = _fix;
    if (fix == null) return true;
    return distanceMetres(pin, fix.point) > pinOffPositionMetres;
  }

  void _onMapReady(SendLocationMapController map) {
    _map = map;
    final at = _pin ?? _fix?.point;
    if (at != null) unawaited(map.moveTo(at, animate: false));
  }

  void _onUserMove() {
    if (!_userMoved) setState(() => _userMoved = true);
  }

  void _onCentreSettled(MapPoint at) {
    if (!mounted) return;
    setState(() => _pin = at);
    _loadNearby(at);
  }

  // --------------------------------------------------------------- nearby

  void _loadNearby(MapPoint at, {bool now = false}) {
    final last = _nearbyAt;
    // The same spot again (a settle after recentring): nothing new nearby.
    if (last != null &&
        _nearby != null &&
        distanceMetres(last, at) < 25 &&
        !_nearbyFailed) {
      return;
    }
    _nearbyDebounce?.cancel();
    if (now) {
      unawaited(_fetchNearby(at));
    } else {
      _nearbyDebounce = Timer(
        const Duration(milliseconds: 400),
        () => unawaited(_fetchNearby(at)),
      );
    }
  }

  Future<void> _fetchNearby(MapPoint at) async {
    setState(() {
      _nearbyAt = at;
      _nearbyLoading = true;
      _nearbyFailed = false;
    });
    try {
      final places = await _services.nearby(at);
      if (!mounted || _nearbyAt != at) return;
      setState(() {
        _nearby = places;
        _nearbyLoading = false;
      });
    } catch (_) {
      if (!mounted || _nearbyAt != at) return;
      setState(() {
        _nearby = const [];
        _nearbyLoading = false;
        _nearbyFailed = true;
      });
    }
  }

  // --------------------------------------------------------------- search

  void _onQueryChanged(String value) {
    _searchDebounce?.cancel();
    final q = value.trim();
    setState(() {
      if (q.length < 2) {
        _results = const [];
        _searching = false;
        _searchFailed = false;
      }
    });
    if (q.length < 2) return;
    _searchDebounce = Timer(
      const Duration(milliseconds: 400),
      () => unawaited(_search(q)),
    );
  }

  Future<void> _search(String q) async {
    setState(() => _searching = true);
    try {
      final results = await _services.search(q, near: _pin ?? _fix?.point);
      if (!mounted || _query.text.trim() != q) return;
      setState(() {
        _results = results;
        _searching = false;
        _searchFailed = false;
      });
    } catch (_) {
      if (!mounted || _query.text.trim() != q) return;
      setState(() {
        _results = const [];
        _searching = false;
        _searchFailed = true;
      });
    }
  }

  // --------------------------------------------------------------- choose

  Future<void> _chooseMine() async {
    final fix = _fix;
    if (fix == null) return;
    final where = await _describe(fix.point);
    if (where == null) return;
    await _choose(
      PickedPlace(
        kind: PickedPlaceKind.myLocation,
        label: 'My location',
        lat: fix.lat,
        lng: fix.lng,
        city: where.city,
        country: where.country,
      ),
    );
  }

  Future<void> _choosePin() async {
    final pin = _pin;
    if (pin == null) return;
    final where = await _describe(pin);
    if (where == null) return;
    final street = where.street?.trim() ?? '';
    await _choose(
      PickedPlace(
        kind: PickedPlaceKind.pin,
        label: clampPlaceText(
          street.isEmpty ? 'Pinned location' : street,
          PickedPlace.maxLabelLength,
        ),
        lat: pin.lat,
        lng: pin.lng,
        city: where.city,
        country: where.country,
      ),
    );
  }

  /// The town and country for a point (the phone's geocoder). An empty
  /// answer when it cannot say; null only when the sheet went away.
  Future<ParsedAddress?> _describe(MapPoint at) async {
    if (_busy) return null;
    setState(() => _busy = true);
    ParsedAddress? where;
    try {
      where = await _services.describe(at);
    } catch (_) {}
    if (!mounted) return null;
    setState(() => _busy = false);
    return where ?? const ParsedAddress(fullAddress: '');
  }

  Future<void> _chooseNearby(NearbyPlace p) => _choose(
    PickedPlace(
      kind: PickedPlaceKind.place,
      label: clampPlaceText(p.name, PickedPlace.maxLabelLength),
      lat: p.lat,
      lng: p.lng,
      city: p.city,
      country: p.country,
    ),
  );

  Future<void> _chooseResult(ParsedAddress suggestion) async {
    if (_busy) return;
    setState(() => _busy = true);
    ParsedAddress? resolved;
    try {
      resolved = await _services.resolve(suggestion);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = false);
    final lat = resolved?.latitude;
    final lng = resolved?.longitude;
    if (resolved == null || lat == null || lng == null) {
      _say("That place couldn't be found on the map. Try another one.");
      return;
    }
    final street = suggestion.street?.trim() ?? '';
    final name =
        street.isNotEmpty
            ? street
            : suggestion.fullAddress.split(',').first.trim();
    // The pin goes to the place: back in the picker, it is "this
    // location", not mine.
    setState(() => _userMoved = true);
    unawaited(_map?.moveTo(MapPoint(lat, lng)));
    await _choose(
      PickedPlace(
        kind: PickedPlaceKind.place,
        label: clampPlaceText(
          name.isEmpty ? resolved.fullAddress : name,
          PickedPlace.maxLabelLength,
        ),
        lat: lat,
        lng: lng,
        city: resolved.city,
        country: resolved.country,
      ),
    );
  }

  /// The note step, then the send. Putting the note step away comes back
  /// here with nothing sent.
  Future<void> _choose(PickedPlace place) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    _photo.value = null;
    final note = await showChatCardCaptionSheet(
      context,
      hintText: 'Add a note',
      preview:
          (close) => PlaceSendPreview(
            place: place,
            photo: _photo,
            onPickPhoto: _services.pickPhoto,
            onClose: close,
          ),
    );
    if (note == null || !mounted) return;

    setState(() => _busy = true);
    final trimmed = clampPlaceText(note, PickedPlace.maxNoteLength);
    // The photo first: the place goes with it or not at all, so the
    // partner never gets half (owner 2026-12-12).
    final photo = _photo.value;
    String? mediaKey;
    if (photo != null && photo.isNotEmpty) {
      try {
        mediaKey = await ref.read(placePhotoUploaderProvider)(
          widget.relationshipId,
          photo,
        );
      } catch (_) {
        if (!mounted) return;
        setState(() => _busy = false);
        _say(
          "Your location wasn't sent because the photo couldn't be "
          'uploaded. Check your connection and try again.',
        );
        return;
      }
      if (!mounted) return;
    }
    final ok = await ref
        .read(presenceRepositoryProvider)
        .postPlaceUpdate(
          relationshipId: widget.relationshipId,
          label: place.label,
          note: trimmed.isEmpty ? null : trimmed,
          latitude: place.lat,
          longitude: place.lng,
          city: place.city,
          country: place.country,
          mediaKey: mediaKey,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(const SendLocationResult());
      return;
    }
    setState(() => _busy = false);
    _say("Your location wasn't sent. Check your connection and try again.");
  }

  void _say(String text) {
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _explain() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _WhatIsShared(),
  );

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mapBuilder = ref.watch(sendLocationMapBuilderProvider);
    return Padding(
      // The list rides above the keyboard while searching.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Inset from the sheet's edges: the map under it is full width,
          // so the close and refresh would sit on the edge (owner
          // 2026-12-12).
          Padding(
            padding: const EdgeInsetsDirectional.only(start: Spacing.md),
            child: BottomSheetHeader(
            // No title beside the close (owner 2026-12-12): the tabs say
            // what this is.
            title: '',
            close: true,
            trailing: CircleIconButton(
              icon: Icons.refresh_rounded,
              size: 44,
              tooltip: 'Find where you are again',
              onPressed: _locating || _busy ? null : _refresh,
            ),
          ),
          ),
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          // Two tabs (owner 2026-12-12): the precise point on the map, and
          // nearby places with search. Both stay alive, so the map isn't
          // rebuilt on the way back.
          Expanded(
            child: TabsWithContent(
              scrollable: false,
              // Swipe between the tabs (owner 2026-12-12). The map keeps
              // every touch on it for itself (an eager recogniser), so a
              // drag on the map moves the map; a swipe anywhere else (the
              // tab bar, the rows, the Nearby list) turns the tab.
              enableSwipe: true,
              keepTabsAlive: true,
              // No gap between the tabs and the map (owner 2026-12-12).
              contentSpacing: 0,
              tabs: [
                AppTabItem(
                  label: 'Precise location',
                  icon: Icons.my_location_rounded,
                  content: _preciseTab(context, theme, mapBuilder),
                ),
                AppTabItem(
                  label: 'Nearby places',
                  icon: Icons.storefront_outlined,
                  content: _nearbyTab(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The map with its fixed centre pin, then what to send: my location or
  /// the point under the pin, live location and a request.
  Widget _preciseTab(
    BuildContext context,
    ThemeData theme,
    SendLocationMapBuilder mapBuilder,
  ) => LayoutBuilder(
    builder:
        (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: mapBuilder(
                      dark: theme.brightness == Brightness.dark,
                      showMyPosition: _access == LocationAccess.granted,
                      onReady: _onMapReady,
                      onCentreSettled: _onCentreSettled,
                      onUserMove: _onUserMove,
                      ornamentBottom: Spacing.sm,
                    ),
                  ),
                  // The pin, fixed at the map's centre: drag the map under
                  // it to choose a point.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: Center(
                          child: Transform.translate(
                            offset: const Offset(0, -20),
                            child: Icon(
                              Icons.location_on,
                              key: const ValueKey('send-location-pin'),
                              size: 40,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: Spacing.md,
                    top: Spacing.sm,
                    child: Column(
                      children: [
                        CircleIconButton(
                          icon: Icons.info_outline_rounded,
                          size: 44,
                          tooltip: 'What is shared',
                          onPressed: _explain,
                        ),
                        if (_fix != null) ...[
                          const SizedBox(height: Spacing.sm),
                          CircleIconButton(
                            icon: Icons.near_me_outlined,
                            size: 44,
                            tooltip: 'Go back to where you are',
                            onPressed: _recentre,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The rows never take more than about half the tab, so the map
            // stays usable with large text.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.5),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(
                  top: Spacing.sm,
                  bottom: Spacing.lg,
                ),
                children: _preciseRows(),
              ),
            ),
          ],
        ),
  );

  /// Search, then the search results or the places near the pin.
  Widget _nearbyTab(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Space above the search on this tab only; the map on the other
      // tab starts right under the tabs (owner 2026-12-12).
      const SizedBox(height: Spacing.md),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        child: SearchFormField(
          controller: _query,
          hintText: 'Search or enter an address',
          isLoading: _searching,
          inputFormatters: [LengthLimitingTextInputFormatter(120)],
          onChanged: _onQueryChanged,
          onClearPressed: () => _onQueryChanged(''),
        ),
      ),
      const SizedBox(height: Spacing.sm),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Spacing.lg),
          children: _nearbyRows(),
        ),
      ),
    ],
  );

  /// The precise tab: my location (or the point under the pin), then the
  /// rows phases 2 and 3 add (live location, request).
  List<Widget> _preciseRows() {
    final rows = <Widget>[];
    final access = _access;
    if (access != null && access != LocationAccess.granted) {
      rows.add(
        _LocationOffNote(
          serviceOff: access == LocationAccess.serviceOff,
          onOpenSettings: () => unawaited(_services.openSettings()),
        ),
      );
    }
    if (_offMyPosition) {
      rows.add(
        _PlaceRow(
          title: 'Send this location',
          subtitle: 'The point under the pin on the map',
          icon: Icons.push_pin_outlined,
          onTap: _busy ? null : () => unawaited(_choosePin()),
        ),
      );
    } else if (_fix != null) {
      rows.add(
        _PlaceRow(
          title: 'Send your current location',
          subtitle: accuracySentence(_fix!.accuracyM),
          icon: Icons.my_location_rounded,
          onTap: _busy ? null : () => unawaited(_chooseMine()),
        ),
      );
    } else if (_locating || access == null) {
      rows.addAll(_skeletons(1, label: 'Finding where you are'));
    } else if (_fixFailed) {
      rows.add(
        const _Line(
          "Your location couldn't be found just now. Tap refresh at the top "
          'to try again, or search for a place in Nearby places.',
        ),
      );
    } else {
      rows.add(const _Line('Move the map to choose a point.'));
    }
    rows.addAll(widget.leadingRows);
    return rows;
  }

  /// The nearby tab: search results while searching, otherwise the places
  /// around the pin (or around me).
  List<Widget> _nearbyRows() {
    final query = _query.text.trim();
    final rows = <Widget>[];

    if (query.isNotEmpty) {
      rows.add(const _Header('Search results'));
      if (_searchFailed) {
        rows.add(
          const _Line(
            "Search isn't available right now. Try again in a moment.",
          ),
        );
      } else if (query.length < 2) {
        rows.add(const _Line('Keep typing to search for a place.'));
      } else if (_results.isEmpty && _searching) {
        rows.addAll(_skeletons(2));
      } else if (_results.isEmpty) {
        rows.add(const _Line('No places match that search.'));
      }
      for (final r in _results) {
        final street = r.street?.trim() ?? '';
        final name =
            street.isNotEmpty ? street : r.fullAddress.split(',').first.trim();
        rows.add(
          _PlaceRow(
            title: name,
            subtitle: r.city ?? r.fullAddress,
            icon: Icons.place_outlined,
            onTap: _busy ? null : () => unawaited(_chooseResult(r)),
          ),
        );
      }
      return rows;
    }

    final access = _access;
    if (_nearbyLoading && (_nearby == null || _nearby!.isEmpty)) {
      rows.addAll(_skeletons(3, label: 'Finding nearby places'));
    } else if (_nearbyFailed) {
      rows.add(
        const _Line(
          "Nearby places can't be shown right now. You can still search for "
          'a place.',
        ),
      );
    } else if (_nearby != null && _nearby!.isEmpty) {
      rows.add(const _Line('No nearby places found'));
    } else if (_nearby == null &&
        _pin == null &&
        access != null &&
        access != LocationAccess.granted) {
      rows.add(
        const _Line(
          'Search for a place, or move the map in Precise location to '
          'choose a point.',
        ),
      );
    }
    for (final p in _nearby ?? const <NearbyPlace>[]) {
      rows.add(
        _PlaceRow(
          title: p.name,
          subtitle: p.address ?? p.city ?? '',
          icon: _iconFor(p.category),
          onTap: _busy ? null : () => unawaited(_chooseNearby(p)),
        ),
      );
    }
    return rows;
  }

  List<Widget> _skeletons(int n, {String label = 'Loading places'}) => [
    Semantics(
      label: label,
      child: Column(
        children: [
          for (var i = 0; i < n; i++)
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.sm,
              ),
              child: Row(
                children: [
                  SchimmerSkeleton(
                    width: 36,
                    height: 36,
                    shape: BoxShape.circle,
                  ),
                  SizedBox(width: Spacing.md),
                  Expanded(
                    child: SchimmerSkeletonRowLines(title: 0.5, subtitle: 0.8),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  ];

  static IconData _iconFor(String? category) {
    final c = category?.toLowerCase() ?? '';
    if (c.contains('cafe') || c.contains('coffee'))
      return Icons.local_cafe_outlined;
    if (c.contains('restaurant') || c.contains('food')) {
      return Icons.restaurant_outlined;
    }
    if (c.contains('bar') || c.contains('pub')) return Icons.local_bar_outlined;
    if (c.contains('hotel') || c.contains('lodging'))
      return Icons.hotel_outlined;
    if (c.contains('park')) return Icons.park_outlined;
    if (c.contains('shop') || c.contains('store') || c.contains('market')) {
      return Icons.storefront_outlined;
    }
    return Icons.place_outlined;
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Spacing.md,
      Spacing.sm,
      Spacing.md,
      Spacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(
            alpha: OpacityTokens.secondaryText,
          ),
        ),
      ),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.sm,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: OpacityTokens.secondaryText),
      ),
    ),
  );
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: InfoRowWidget(
      title: title,
      subtitle: subtitle,
      icon: icon,
      onTap: onTap,
      // An arrow: choosing a place leads to the note step (owner
      // 2026-12-12).
      showTrailingArrow: true,
      titleMaxLines: 2,
      subTitleMaxLines: 2,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
    ),
  );
}

/// Shown when Attune can't read the location: the picker still works
/// through search.
class _LocationOffNote extends StatelessWidget {
  const _LocationOffNote({
    required this.serviceOff,
    required this.onOpenSettings,
  });

  final bool serviceOff;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          serviceOff
              ? 'Location is turned off on this phone, so your current '
                  'location is not shown. You can still search for a place, '
                  'or turn location on in Settings.'
              : "Attune can't see where you are, so your current location is "
                  'not shown. You can still search for a place, or allow '
                  'location for Attune in Settings.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        AppTextButton(
          text: 'Open Settings',
          alignment: Alignment.centerLeft,
          minimumSize: const Size(44, 44),
          onPressed: onOpenSettings,
        ),
      ],
    ),
  );
}

/// The map's info button: what the other person receives, in plain words.
class _WhatIsShared extends StatelessWidget {
  const _WhatIsShared();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return SafeArea(
      top: false,
      // Scrolls with large text or a short screen (phase 2 added the live
      // paragraph).
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.md,
          0,
          Spacing.md,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BottomSheetHeader(title: 'What is shared'),
            Text(
              'Only the place you choose is sent, once, when you tap send. '
              'Your partner sees it in the chat as a small map with its name '
              'and your note, and can open it in Maps.',
              style: style,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              'Attune never shares where you are on its own, and nothing '
              'updates after you send it. Within 5 minutes of sending, you '
              'can delete the message, and its place is deleted with it. '
              'After that, it stays in the chat.',
              style: style,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              'If you choose to share your live location, your partner sees '
              'where you are as you move, for 15 minutes, 1 hour or 8 hours. '
              'Only your latest location is kept, and it is deleted when '
              'sharing stops.',
              style: style,
            ),
          ],
        ),
      ),
    );
  }
}
