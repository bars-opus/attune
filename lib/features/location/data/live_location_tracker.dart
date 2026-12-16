import 'package:attune/core/utils/device_localizations.dart';
import 'dart:async';

import 'package:attune/features/location/data/presence_sampler.dart';
import 'package:attune/features/location/data/send_location_services.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// The phone's location while a live share runs (tests use a fake).
abstract class LiveLocationTracker {
  /// Whether a fix is possible right now. Never prompts.
  Future<LocationAccess> access();

  /// One precise fix for the share's first point, or null.
  Future<LocationFix?> currentFix();

  /// The phone's position as it moves, in the background too, until the
  /// subscription is cancelled. Errors when location is turned off or
  /// Attune's permission is taken back: the share then stops.
  ///
  /// [notificationText] is Android's foreground-service notification while
  /// sharing ("Sharing your location with Ama until 09:40 AM").
  Stream<LocationFix> watch({required String notificationText});
}

/// Geolocator, configured for a share the person started and can see:
///  * iOS: "While using the app" authorisation only (never Always), with
///    background updates allowed and the blue location indicator shown
///    (UIBackgroundModes location in Info.plist).
///  * Android: a foreground service with an ongoing notification saying who
///    sees the location and until when (FOREGROUND_SERVICE_LOCATION).
/// About every 15 seconds or 25 metres, whichever the platform offers.
class GeolocatorLiveLocationTracker implements LiveLocationTracker {
  GeolocatorLiveLocationTracker({
    required PresenceSampler sampler,
    required SendLocationServices services,
  }) : _sampler = sampler,
       _services = services;

  final PresenceSampler _sampler;
  final SendLocationServices _services;

  @override
  Future<LocationAccess> access() => _sampler.access();

  @override
  Future<LocationFix?> currentFix() => _services.currentFix();

  @override
  Stream<LocationFix> watch({required String notificationText}) {
    StreamSubscription<Position>? positions;
    StreamSubscription<ServiceStatus>? service;
    late final StreamController<LocationFix> out;
    out = StreamController<LocationFix>(
      onListen: () {
        positions = Geolocator.getPositionStream(
          locationSettings: settingsFor(
            defaultTargetPlatform,
            notificationText: notificationText,
          ),
        ).listen(
          (p) => out.add(
            LocationFix(
              lat: p.latitude,
              lng: p.longitude,
              accuracyM: p.accuracy,
            ),
          ),
          onError: out.addError,
        );
        try {
          service = Geolocator.getServiceStatusStream().listen((status) {
            if (status == ServiceStatus.disabled && !out.isClosed) {
              out.addError(const LocationServiceDisabledException());
            }
          }, onError: (Object _) {});
        } catch (_) {
          // No service stream here: the position stream's own error stops it.
        }
      },
      onCancel: () async {
        await positions?.cancel();
        await service?.cancel();
      },
    );
    return out.stream;
  }

  /// The platform's settings for a live share.
  @visibleForTesting
  static LocationSettings settingsFor(
    TargetPlatform platform, {
    required String notificationText,
  }) {
    switch (platform) {
      case TargetPlatform.android:
        return AndroidSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: liveDistanceFilterMetres,
          intervalDuration: liveMinSendGap,
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: deviceLocalizations().location_notifTitle,
            notificationText: notificationText,
            notificationChannelName: deviceLocalizations().location_notifChannel,
            setOngoing: true,
            enableWakeLock: true,
          ),
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return AppleSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: liveDistanceFilterMetres,
          activityType: ActivityType.other,
          pauseLocationUpdatesAutomatically: false,
          allowBackgroundLocationUpdates: true,
          showBackgroundLocationIndicator: true,
        );
      default:
        return const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: liveDistanceFilterMetres,
        );
    }
  }
}
