import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/repositories/credential_store.dart';

class FlutterCredentialStore implements CredentialStore {
  FlutterCredentialStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _keyPrefix = 'maker_hub.project.credentials.';

  final FlutterSecureStorage _storage;

  @override
  Future<Map<String, String>> read(String projectId) async {
    final value = await _storage.read(key: '$_keyPrefix$projectId');
    if (value == null) {
      return const {};
    }

    final Object? decoded = jsonDecode(value);
    if (decoded is! Map) {
      throw const FormatException('Stored project credentials are invalid.');
    }

    final credentials = <String, String>{};
    for (final entry in decoded.entries) {
      if (entry.key is! String || entry.value is! String) {
        throw const FormatException('Stored project credentials are invalid.');
      }
      credentials[entry.key as String] = entry.value as String;
    }
    return credentials;
  }

  @override
  Future<void> write(String projectId, Map<String, String> credentials) async {
    final key = '$_keyPrefix$projectId';
    if (credentials.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: jsonEncode(credentials));
  }

  @override
  Future<void> delete(String projectId) async {
    await _storage.delete(key: '$_keyPrefix$projectId');
  }
}
