import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PasswordService {
  PasswordService._();

  static final PasswordService _instance = PasswordService._();
  static PasswordService get instance => _instance;

  final _auth = LocalAuthentication();
  static const _pinKey = 'app_pin';
  static const _biometricKey = 'use_biometric';

  Future<bool> get hasPin async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_pinKey) ?? '').isNotEmpty;
  }

  Future<bool> get useBiometric async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_biometricKey) ?? false;
  }

  Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString(_pinKey);
    return (pin == null || pin.isEmpty) ? null : pin;
  }

  Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<void> removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.setBool(_biometricKey, false);
  }

  Future<void> setUseBiometric(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricKey, value);
  }

  Future<bool> get canUseBiometric async {
    try {
      return await _auth.canCheckBiometrics ||
          await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticateWithBiometric() async {
    try {
      return await _auth.authenticate(
        localizedReason: '请验证身份以解锁日记',
        options: const AuthenticationOptions(
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticate({String? pin}) async {
    if (await useBiometric) {
      return authenticateWithBiometric();
    }
    if (pin != null) {
      final stored = await getPin();
      return pin == stored;
    }
    return false;
  }
}
