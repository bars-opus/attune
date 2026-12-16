import 'dart:async';

import 'package:attune/core/config/env.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

/// The seam between the location picker and the map engine. Mapbox in the
/// app; a fake in tests (the native map does not run in widget tests).
abstract class SendLocationMapController {
  /// Moves the camera to [to] (the pin follows: it is fixed at the centre).
  Future<void> moveTo(MapPoint to, {bool animate = true});
}

typedef SendLocationMapBuilder =
    Widget Function({
      required bool dark,

      /// Draws the phone's own position dot (only with permission).
      required bool showMyPosition,
      required ValueChanged<SendLocationMapController> onReady,

      /// The point under the centre pin whenever the camera comes to rest.
      required ValueChanged<MapPoint> onCentreSettled,

      /// The person started moving the map themselves.
      required VoidCallback onUserMove,

      /// How far up the Mapbox logo and attribution sit (above the list).
      required double ornamentBottom,
    });

Widget mapboxSendLocationMapBuilder({
  required bool dark,
  required bool showMyPosition,
  required ValueChanged<SendLocationMapController> onReady,
  required ValueChanged<MapPoint> onCentreSettled,
  required VoidCallback onUserMove,
  required double ornamentBottom,
}) => MapboxSendLocationMap(
  dark: dark,
  showMyPosition: showMyPosition,
  onReady: onReady,
  onCentreSettled: onCentreSettled,
  onUserMove: onUserMove,
  ornamentBottom: ornamentBottom,
);

/// The picker's map: the couple map's Mapbox setup (token set once in
/// main.dart; its tile cache is cleared on quick exit with the couple
/// map's), a flat camera, the pin drawn by the sheet over the centre.
class MapboxSendLocationMap extends StatefulWidget {
  const MapboxSendLocationMap({
    super.key,
    required this.dark,
    required this.showMyPosition,
    required this.onReady,
    required this.onCentreSettled,
    required this.onUserMove,
    required this.ornamentBottom,
  });

  final bool dark;
  final bool showMyPosition;
  final ValueChanged<SendLocationMapController> onReady;
  final ValueChanged<MapPoint> onCentreSettled;
  final VoidCallback onUserMove;
  final double ornamentBottom;

  @override
  State<MapboxSendLocationMap> createState() => _MapboxSendLocationMapState();
}

class _MapboxSendLocationMapState extends State<MapboxSendLocationMap>
    implements SendLocationMapController {
  MapboxMap? _map;

  @override
  void dispose() {
    _map = null;
    super.dispose();
  }

  @override
  void didUpdateWidget(MapboxSendLocationMap old) {
    super.didUpdateWidget(old);
    if (old.showMyPosition != widget.showMyPosition) {
      unawaited(_applyPuck());
    }
    if (old.dark != widget.dark) unawaited(_applyLight());
  }

  @override
  Future<void> moveTo(MapPoint to, {bool animate = true}) async {
    final map = _map;
    if (map == null) return;
    final camera = CameraOptions(
      center: Point(coordinates: Position(to.lng, to.lat)),
      zoom: 16.5,
    );
    try {
      animate
          ? await map.easeTo(camera, MapAnimationOptions(duration: 400))
          : await map.setCamera(camera);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (Environment.mapboxAccessToken.isEmpty) {
      // No token (a local build): no map, the list still works.
      return ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      );
    }
    // The list below is the screen reader's way through; the map is a
    // picture with a pin on it.
    return ExcludeSemantics(
      child: MapWidget(
        key: const ValueKey('send-location-map'),
        styleUri: MapboxStyles.STANDARD,
        // ignore: deprecated_member_use
        cameraOptions: CameraOptions(zoom: 1.5),
        gestureRecognizers: {
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
        onMapCreated: _created,
        onStyleLoadedListener: (_) => unawaited(_applyLight()),
        onScrollListener: (_) => widget.onUserMove(),
        onMapIdleListener: (_) => unawaited(_settled()),
      ),
    );
  }

  Future<void> _created(MapboxMap map) async {
    _map = map;
    try {
      await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
      await map.compass.updateSettings(CompassSettings(enabled: false));
      await map.gestures.updateSettings(
        GesturesSettings(pitchEnabled: false, rotateEnabled: false),
      );
      // Mapbox's terms require the logo and attribution to stay visible.
      await map.logo.updateSettings(
        LogoSettings(
          position: OrnamentPosition.BOTTOM_LEFT,
          marginBottom: widget.ornamentBottom,
          marginLeft: 16,
        ),
      );
      await map.attribution.updateSettings(
        AttributionSettings(
          position: OrnamentPosition.BOTTOM_RIGHT,
          marginBottom: widget.ornamentBottom,
          marginRight: 16,
        ),
      );
      await _applyPuck();
    } catch (_) {}
    if (mounted) widget.onReady(this);
  }

  /// My own position dot: this phone's own fix, drawn on this phone only.
  Future<void> _applyPuck() async {
    final map = _map;
    if (map == null) return;
    try {
      await map.location.updateSettings(
        LocationComponentSettings(
          enabled: widget.showMyPosition,
          pulsingEnabled: false,
        ),
      );
    } catch (_) {}
  }

  Future<void> _applyLight() async {
    final map = _map;
    if (map == null) return;
    try {
      await map.style.setStyleImportConfigProperty(
        'basemap',
        'lightPreset',
        widget.dark ? 'night' : 'day',
      );
    } catch (_) {}
  }

  Future<void> _settled() async {
    final map = _map;
    if (map == null) return;
    try {
      final state = await map.getCameraState();
      // The world view before the first fix is not a choice.
      if (state.zoom < 10) return;
      final c = state.center.coordinates;
      if (!mounted) return;
      widget.onCentreSettled(MapPoint(c.lat.toDouble(), c.lng.toDouble()));
    } catch (_) {}
  }
}
