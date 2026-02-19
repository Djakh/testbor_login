import '../entities/token_pair.dart';

abstract class AuthRepository {
  Future<TokenPair?> getValidUserToken();
  Future<TokenPair> ensureAnonymousToken();
  Future<void> requestOtp(String phone);
  Future<TokenPair> loginOrSignup(String phone, String pinCode);
  Future<void> logout();
}
