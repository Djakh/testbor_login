import '../../core/utils/jwt_utils.dart';
import '../../domain/entities/token_pair.dart';

class TokenPairModel extends TokenPair {
  const TokenPairModel({
    required super.accessToken,
    required super.refreshToken,
    required super.accessExpiresAt,
    required super.refreshExpiresAt,
  });

  factory TokenPairModel.fromGraphql(Map<String, dynamic> json) {
    final token = json['token']?.toString() ?? '';
    final refresh = json['refreshToken']?.toString() ?? '';
    final accessExpiry = JwtUtils.getExpiry(token) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final refreshExpiry = JwtUtils.getExpiry(refresh) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return TokenPairModel(
      accessToken: token,
      refreshToken: refresh,
      accessExpiresAt: accessExpiry,
      refreshExpiresAt: refreshExpiry,
    );
  }
}
