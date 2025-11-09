import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/foundation.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  final LocalAuthentication _localAuth = LocalAuthentication();

  factory BiometricService() {
    return _instance;
  }

  BiometricService._internal();

  /// Check if biometric authentication is available
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();

      if (!canAuthenticate) {
        return false;
      }

      final List<BiometricType> availableBiometrics = await _localAuth.getAvailableBiometrics();

      // Check for fingerprint, face, or iris
      return availableBiometrics.contains(BiometricType.fingerprint) ||
             availableBiometrics.contains(BiometricType.face) ||
             availableBiometrics.contains(BiometricType.iris);
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Error checking biometric availability: $e');
      }
      return false;
    }
  }

  /// Get list of available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Error getting available biometrics: $e');
      }
      return [];
    }
  }

  /// Authenticate with biometrics
  Future<bool> authenticate({
    String title = 'Authentification biométrique',
    String subtitle = 'Utilisez votre empreinte ou votre visage',
    String description = 'Confirmer votre identité pour continuer',
    String negativeButton = 'Annuler',
  }) async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: description,
        authMessages: const [],
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
          useErrorDialogs: true,
        ),
      );

      return didAuthenticate;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Error during biometric authentication: $e');
      }
      return false;
    }
  }

  /// Get biometric type display name
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Reconnaissance faciale';
      case BiometricType.fingerprint:
        return 'Empreinte digitale';
      case BiometricType.iris:
        return 'Reconnaissance irienne';
      case BiometricType.strong:
        return 'Authentification forte';
      case BiometricType.weak:
        return 'Authentification faible';
      default:
        return 'Biométrie';
    }
  }

  /// Check if device supports biometric authentication
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Error checking device support: $e');
      }
      return false;
    }
  }

  /// Stop authentication
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Error stopping authentication: $e');
      }
    }
  }
}