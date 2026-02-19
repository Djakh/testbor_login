import 'package:graphql_flutter/graphql_flutter.dart';

class GraphQLErrorParser {
  static String messageFromException(OperationException exception) {
    if (exception.graphqlErrors.isNotEmpty) {
      final messages = exception.graphqlErrors
          .map((e) => e.message)
          .where((m) => m.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) {
        return messages.join('\n');
      }
    }
    final linkException = exception.linkException;
    if (linkException != null) {
      return linkException.toString();
    }
    return 'Unknown GraphQL error';
  }
}
