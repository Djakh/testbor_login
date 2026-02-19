import '../../core/graphql/graphql_exceptions.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../domain/entities/token_pair.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService storage,
  })  : _remoteDataSource = remoteDataSource,
        _storage = storage;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _storage;

  @override
  Future<TokenPair?> getValidUserToken() async {
    final pair = await _readTokenPair(isUser: true);
    if (pair == null) return null;
    if (_isExpired(pair.accessExpiresAt)) {
      await _clearUserTokens();
      return null;
    }
    return pair;
  }

  @override
  Future<TokenPair> ensureAnonymousToken() async {
    final pair = await _readTokenPair(isUser: false);
    if (pair != null && !_isExpired(pair.accessExpiresAt)) {
      return pair;
    }

    final fresh = await _remoteDataSource.fetchAnonymousToken();
    await _storeTokenPair(fresh, isUser: false);
    return fresh;
  }

  @override
  Future<void> requestOtp(String phone) async {
    final anon = await ensureAnonymousToken();
    if (_isExpired(anon.accessExpiresAt)) {
      throw AuthRequiredException('Anonymous session expired');
    }
    await _remoteDataSource.requestOtp(
      phone: phone,
      anonymousToken: anon.accessToken,
    );
  }

  @override
  Future<TokenPair> loginOrSignup(String phone, String pinCode) async {
    final pair = await _remoteDataSource.loginOrSignup(
      phone: phone,
      pinCode: pinCode,
    );
    await _storeTokenPair(pair, isUser: true);
    return pair;
  }

  @override
  Future<void> logout() async {
    await _clearUserTokens();
  }

  Future<TokenPair?> _readTokenPair({required bool isUser}) async {
    final accessKey = isUser
        ? StorageKeys.userAccessToken
        : StorageKeys.anonymousAccessToken;
    final refreshKey = isUser
        ? StorageKeys.userRefreshToken
        : StorageKeys.anonymousRefreshToken;
    final accessExpiryKey = isUser
        ? StorageKeys.userAccessExpiry
        : StorageKeys.anonymousAccessExpiry;
    final refreshExpiryKey = isUser
        ? StorageKeys.userRefreshExpiry
        : StorageKeys.anonymousRefreshExpiry;

    final accessToken = await _storage.readString(accessKey);
    final refreshToken = await _storage.readString(refreshKey);
    final accessExpiry = await _storage.readDateTime(accessExpiryKey);
    final refreshExpiry = await _storage.readDateTime(refreshExpiryKey);

    if (accessToken == null || refreshToken == null) return null;
    if (accessToken.isEmpty || refreshToken.isEmpty) return null;
    if (accessExpiry == null || refreshExpiry == null) return null;

    return TokenPair(
      accessToken: accessToken,
      refreshToken: refreshToken,
      accessExpiresAt: accessExpiry,
      refreshExpiresAt: refreshExpiry,
    );
  }

  Future<void> _storeTokenPair(TokenPair pair, {required bool isUser}) async {
    final accessKey = isUser
        ? StorageKeys.userAccessToken
        : StorageKeys.anonymousAccessToken;
    final refreshKey = isUser
        ? StorageKeys.userRefreshToken
        : StorageKeys.anonymousRefreshToken;
    final accessExpiryKey = isUser
        ? StorageKeys.userAccessExpiry
        : StorageKeys.anonymousAccessExpiry;
    final refreshExpiryKey = isUser
        ? StorageKeys.userRefreshExpiry
        : StorageKeys.anonymousRefreshExpiry;

    await _storage.writeString(accessKey, pair.accessToken);
    await _storage.writeString(refreshKey, pair.refreshToken);
    await _storage.writeDateTime(accessExpiryKey, pair.accessExpiresAt);
    await _storage.writeDateTime(refreshExpiryKey, pair.refreshExpiresAt);
  }

  Future<void> _clearUserTokens() async {
    await _storage.delete(StorageKeys.userAccessToken);
    await _storage.delete(StorageKeys.userRefreshToken);
    await _storage.delete(StorageKeys.userAccessExpiry);
    await _storage.delete(StorageKeys.userRefreshExpiry);
  }

  bool _isExpired(DateTime expiry) {
    final now = DateTime.now().toUtc();
    return !expiry.isAfter(now);
  }
}
