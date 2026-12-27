import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Asks the device to confirm who is holding it.
abstract interface class Authenticator {
  /// Whether the device has a screen lock or biometrics to ask for.
  Future<bool> isAvailable();

  /// True when the user was confirmed.
  Future<bool> authenticate(String reason);
}

class DeviceAuthenticator implements Authenticator {
  DeviceAuthenticator() : _auth = LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // The screen lock is accepted too, so a wet finger or a broken sensor
      // does not shut the user out.
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      // Cancelled, locked out or not set up. The app stays locked and the
      // button lets the user try again.
      return false;
    }
  }
}

final authenticatorProvider = Provider<Authenticator>(
  (ref) => DeviceAuthenticator(),
);
