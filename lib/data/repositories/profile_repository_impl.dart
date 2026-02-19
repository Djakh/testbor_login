import '../../core/graphql/graphql_exceptions.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileRemoteDataSource remoteDataSource,
    required SecureStorageService storage,
  })  : _remoteDataSource = remoteDataSource,
        _storage = storage;

  final ProfileRemoteDataSource _remoteDataSource;
  final SecureStorageService _storage;

  @override
  Future<UserProfile> fetchProfile() async {
    final accessToken = await _storage.readString(StorageKeys.userAccessToken);
    final accessExpiry = await _storage.readDateTime(StorageKeys.userAccessExpiry);

    if (accessToken == null || accessToken.isEmpty) {
      throw AuthRequiredException('No access token');
    }
    if (accessExpiry == null || !_isValid(accessExpiry)) {
      throw AuthRequiredException('Session expired');
    }

    return _remoteDataSource.fetchProfile(accessToken: accessToken);
  }

  bool _isValid(DateTime expiry) {
    final now = DateTime.now().toUtc();
    return expiry.isAfter(now);
  }
}
