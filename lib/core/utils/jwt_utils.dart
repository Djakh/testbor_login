import 'dart:convert';

class JwtUtils {
  static DateTime? getExpiry(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final payload = parts[1];
    final normalized = _normalizeBase64(payload);
    try {
      final decoded = utf8.decode(base64Url.decode(normalized));
      final jsonMap = json.decode(decoded);
      if (jsonMap is! Map<String, dynamic>) return null;
      final exp = jsonMap['exp'];
      if (exp is! num) return null;
      final seconds = exp.toInt();
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
    } catch (_) {
      return null;
    }
  }

  static bool isExpired(String token, {DateTime? now}) {
    final expiry = getExpiry(token);
    if (expiry == null) return true;
    final current = (now ?? DateTime.now()).toUtc();
    return !expiry.isAfter(current);
  }

  static String _normalizeBase64(String value) {
    final pad = value.length % 4;
    if (pad == 0) return value;
    return value + ('=' * (4 - pad));
  }
}
