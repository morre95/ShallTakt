import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Window flags and the foreground service that keeps sessions alive.
abstract interface class DeviceService {
  Future<void> setKeepScreenOn({required bool enabled});

  /// Hides the app from screenshots and the app switcher.
  Future<void> setSecureScreen({required bool enabled});

  /// Asks for permission to show notifications. True if granted.
  Future<bool> requestNotificationPermission();

  Future<void> startSessionService({
    required String title,
    required String body,
    required String channelName,
  });

  Future<void> stopSessionService();
}

/// Talks to `MainActivity.kt`.
class MethodChannelDeviceService implements DeviceService {
  const MethodChannelDeviceService();

  static const _channel = MethodChannel('app.shelltakt.mobile/device');

  @override
  Future<void> setKeepScreenOn({required bool enabled}) =>
      _channel.invokeMethod('setKeepScreenOn', enabled);

  @override
  Future<void> setSecureScreen({required bool enabled}) =>
      _channel.invokeMethod('setSecureScreen', enabled);

  @override
  Future<bool> requestNotificationPermission() async =>
      await _channel.invokeMethod<bool>('requestNotificationPermission') ??
      false;

  @override
  Future<void> startSessionService({
    required String title,
    required String body,
    required String channelName,
  }) => _channel.invokeMethod('startSessionService', {
    'title': title,
    'body': body,
    'channelName': channelName,
  });

  @override
  Future<void> stopSessionService() =>
      _channel.invokeMethod('stopSessionService');
}

/// Used where the native side is not implemented yet (iOS).
class UnsupportedDeviceService implements DeviceService {
  const UnsupportedDeviceService();

  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {}

  @override
  Future<void> setSecureScreen({required bool enabled}) async {}

  @override
  Future<bool> requestNotificationPermission() async => false;

  @override
  Future<void> startSessionService({
    required String title,
    required String body,
    required String channelName,
  }) async {}

  @override
  Future<void> stopSessionService() async {}
}

final deviceServiceProvider = Provider<DeviceService>(
  (ref) => Platform.isAndroid
      ? const MethodChannelDeviceService()
      : const UnsupportedDeviceService(),
);
