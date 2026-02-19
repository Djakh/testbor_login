import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> readString(String key) async {
    return _storage.read(key: key);
  }

  Future<void> writeDateTime(String key, DateTime value) async {
    await _storage.write(key: key, value: value.toUtc().toIso8601String());
  }

  Future<DateTime?> readDateTime(String key) async {
    final value = await _storage.read(key: key);
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toUtc();
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}

class StorageKeys {
  static const String anonymousAccessToken = 'anonymousAccessToken';
  static const String anonymousRefreshToken = 'anonymousRefreshToken';
  static const String anonymousAccessExpiry = 'anonymousAccessExpiry';
  static const String anonymousRefreshExpiry = 'anonymousRefreshExpiry';

  static const String userAccessToken = 'userAccessToken';
  static const String userRefreshToken = 'userRefreshToken';
  static const String userAccessExpiry = 'userAccessExpiry';
  static const String userRefreshExpiry = 'userRefreshExpiry';
}
