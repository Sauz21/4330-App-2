import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountService {
  AccountService(this._preferences);

  static const _accountsKey = 'local_accounts';
  final SharedPreferences _preferences;

  Future<bool> createAccount({
    required String username,
    required String password,
  }) async {
    final accounts = _accounts;
    final normalizedUsername = _normalizeUsername(username);
    if (accounts.containsKey(normalizedUsername)) {
      return false;
    }

    accounts[normalizedUsername] = _hashPassword(password);
    await _preferences.setString(_accountsKey, jsonEncode(accounts));
    return true;
  }

  bool authenticate({
    required String username,
    required String password,
  }) {
    return _accounts[_normalizeUsername(username)] == _hashPassword(password);
  }

  Map<String, String> get _accounts {
    final raw = _preferences.getString(_accountsKey);
    if (raw == null) {
      return <String, String>{};
    }

    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? decoded.map((key, value) => MapEntry('$key', '$value'))
          : <String, String>{};
    } on FormatException {
      return <String, String>{};
    }
  }

  String _normalizeUsername(String username) => username.trim().toLowerCase();

  String _hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();
}