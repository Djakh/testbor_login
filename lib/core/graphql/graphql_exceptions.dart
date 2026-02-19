class GraphqlRequestException implements Exception {
  GraphqlRequestException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRequiredException implements Exception {
  AuthRequiredException(this.message);
  final String message;

  @override
  String toString() => message;
}
