import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricManager {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Verifies if the physical smartphone device has hardware support and enrolled biometrics
  static Future<bool> isBiometricHardwareAvailable() async {
    try {
      final bool canCheckBiometrics = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      return canCheckBiometrics && isDeviceSupported;
    } on PlatformException catch (e) {
      debugPrint("Biometric Availability Error: ${e.message}");
      return false;
    }
  }

  /// Returns list of enrolled biometric types on the device (e.g., fingerprint, face)
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      debugPrint("Get Biometrics Error: ${e.message}");
      return [];
    }
  }

  /// Triggers native biometric or device credentials (PIN/Pattern) prompt
  static Future<bool> authenticateUser({
    String reason = 'Please authenticate to access Pesa Guard financial ledger',
    bool allowDeviceCredentials = true,
  }) async {
    try {
      bool isAvailable = await isBiometricHardwareAvailable();
      if (!isAvailable) {
        debugPrint("Biometric hardware not available or supported.");
        return false;
      }

      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
        biometricOnly: !allowDeviceCredentials,
      );
    } on PlatformException catch (e) {
      // Handles errors cleanly without relying on error_codes.dart
      if (e.code == 'NotAvailable') {
        debugPrint("Biometrics not available on device.");
      } else if (e.code == 'NotEnrolled') {
        debugPrint("No biometrics enrolled on device.");
      } else if (e.code == 'LockedOut' || e.code == 'PermanentlyLockedOut') {
        debugPrint("Biometric auth locked out due to too many attempts.");
      } else {
        debugPrint("Biometric Auth PlatformException: ${e.code} - ${e.message}");
      }
      return false;
    } catch (e) {
      debugPrint("Unexpected Auth Error: $e");
      return false;
    }
  }
}