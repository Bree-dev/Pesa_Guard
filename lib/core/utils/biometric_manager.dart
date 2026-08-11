import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricManager {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Verifies if the physical smartphone device has an active hardware scanner chip
  static Future<bool> isBiometricHardwareAvailable() async {
    try {
      final bool canCheckBiometrics = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      return canCheckBiometrics && isDeviceSupported;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Triggers the native fingerprint or Face ID scanner prompt sheet
  static Future<bool> authenticateUser() async {
    try {
      bool isAvailable = await isBiometricHardwareAvailable();
      if (!isAvailable) return false;

      return await _auth.authenticate(
        localizedReason: 'Please verify your fingerprint to unlock Pesa Guard secure ledger books',
        persistAcrossBackgrounding: true, //  Replaces stickyAuth in v3.0.x
        biometricOnly: true, //  Moved to top-level parameter in v3.0.x
      );
    } on PlatformException catch (_) {
      return false;
    }
  }
}
