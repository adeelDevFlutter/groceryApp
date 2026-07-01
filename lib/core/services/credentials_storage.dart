// lib/core/services/credentials_storage.dart
import 'dart:convert';
import 'package:get_storage/get_storage.dart';

class CredentialsStorage {
  static final _box = GetStorage('credentials');

  static const _keyEmail    = 'saved_email';
  static const _keyPassword = 'saved_password';
  static const _keyRemember = 'remember_me';

  // ── Simple XOR obfuscation so password isn't plaintext in storage ──
  // Not encryption — just prevents casual reading of the storage file.
  static final _xorKey = r'gr0c3ry@pp$3cr3t'; // change to anything unique

  static String _obfuscate(String input) {
    final keyBytes = utf8.encode(_xorKey);
    final inputBytes = utf8.encode(input);
    final result = List<int>.generate(
      inputBytes.length,
      (i) => inputBytes[i] ^ keyBytes[i % keyBytes.length],
    );
    return base64.encode(result);
  }

  static String _deobfuscate(String input) {
    try {
      final keyBytes = utf8.encode(_xorKey);
      final inputBytes = base64.decode(input);
      final result = List<int>.generate(
        inputBytes.length,
        (i) => inputBytes[i] ^ keyBytes[i % keyBytes.length],
      );
      return utf8.decode(result);
    } catch (_) {
      return ''; // corrupted/empty storage — return empty gracefully
    }
  }

  /// Save credentials. Call only when "Remember Me" is checked + login succeeds.
  static Future<void> save({
    required String email,
    required String password,
  }) async {
    await _box.write(_keyEmail, email);
    await _box.write(_keyPassword, _obfuscate(password));
    await _box.write(_keyRemember, true);
  }

  /// Clear saved credentials. Call when user unchecks "Remember Me"
  /// or when they explicitly log out without "Remember Me" enabled.
  static Future<void> clear() async {
    await _box.remove(_keyEmail);
    await _box.remove(_keyPassword);
    await _box.write(_keyRemember, false);
  }

  /// Returns saved credentials if "Remember Me" was enabled, else null.
  /// Synchronous — reads are instant from GetStorage, perfect for initState.
  static Map<String, String>? getSaved() {
    final remember = _box.read<bool>(_keyRemember) ?? false;
    if (!remember) return null;

    final email    = _box.read<String>(_keyEmail) ?? '';
    final password = _box.read<String>(_keyPassword) ?? '';

    if (email.isEmpty || password.isEmpty) return null;

    return {
      'email':    email,
      'password': _deobfuscate(password),
    };
  }

  static bool get isRememberMeEnabled =>
      _box.read<bool>(_keyRemember) ?? false;
}