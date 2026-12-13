import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:sembast/sembast.dart';

import 'database_service.dart';

class AuthUser {
  final String username;
  final String role;
  final String department;

  const AuthUser({
    required this.username,
    required this.role,
    required this.department,
  });
}

class AuthService {
  static final StoreRef<String, Map<String, dynamic>> _accountStore =
      stringMapStoreFactory.store('accounts');

  static final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  // Password sementara untuk seluruh akun demo.
  static const String temporaryPassword = 'DPlan#2026!';

  // Membuat hash password dengan salt acak.
  static Future<Map<String, String>> _createPasswordHash(
    String password,
  ) async {
    final random = Random.secure();

    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    final secretKey = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    final hash = await secretKey.extractBytes();

    return {
      'salt': base64Encode(salt),
      'passwordHash': base64Encode(hash),
    };
  }

  // Memeriksa password yang dimasukkan.
  static Future<bool> _verifyPassword(
    String password,
    String saltString,
    String savedHash,
  ) async {
    final salt = base64Decode(saltString);

    final secretKey = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    final hash = await secretKey.extractBytes();

    return base64Encode(hash) == savedHash;
  }

  // Membuat enam akun awal jika belum tersedia.
  static Future<void> initializeAccounts() async {
    final db = await DatabaseService.database;

    final defaultAccounts = [
      {
        'username': 'kadep_psdm',
        'role': 'Kadep',
        'department': 'PSDM',
      },
      {
        'username': 'kadep_kastrad',
        'role': 'Kadep',
        'department': 'Kastrad',
      },
      {
        'username': 'kadep_sosmas',
        'role': 'Kadep',
        'department': 'Sosmas',
      },
      {
        'username': 'kadep_kwu',
        'role': 'Kadep',
        'department': 'Kewirausahaan',
      },
      {
        'username': 'kadep_kominfo',
        'role': 'Kadep',
        'department': 'Kominfo',
      },
      {
        'username': 'bph',
        'role': 'BPH',
        'department': 'Semua',
      },
    ];

    for (final account in defaultAccounts) {
      final username = account['username']!;

      final existingAccount =
          await _accountStore.record(username).get(db);

      // Jangan menimpa akun yang sudah ada.
      if (existingAccount != null) {
        continue;
      }

      final passwordData = await _createPasswordHash(
        temporaryPassword,
      );

      await _accountStore.record(username).put(db, {
        'username': username,
        'role': account['role'],
        'department': account['department'],
        'salt': passwordData['salt'],
        'passwordHash': passwordData['passwordHash'],
      });
    }
  }

  // Proses login pengguna.
  static Future<AuthUser?> login(
    String username,
    String password,
  ) async {
    final db = await DatabaseService.database;

    final cleanUsername = username.trim().toLowerCase();

    final account = await _accountStore
        .record(cleanUsername)
        .get(db);

    if (account == null) {
      return null;
    }

    final isPasswordCorrect = await _verifyPassword(
      password,
      account['salt'] as String,
      account['passwordHash'] as String,
    );

    if (!isPasswordCorrect) {
      return null;
    }

    return AuthUser(
      username: account['username'] as String,
      role: account['role'] as String,
      department: account['department'] as String,
    );
  }
}
