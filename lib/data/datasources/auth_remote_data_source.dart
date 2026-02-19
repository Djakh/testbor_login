import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/graphql/graphql_client_factory.dart';
import '../../core/graphql/graphql_error_parser.dart';
import '../../core/graphql/graphql_exceptions.dart';
import '../models/token_pair_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({required GraphQLClient client}) : _client = client;

  final GraphQLClient _client;

  static const String _anonymousTokenQuery = r'''
query AnonymousToken {
  anonymousToken {
    refreshToken
    token
  }
}
''';

  static const String _otpMutation = r'''
mutation Otp($phone: String!) {
  otp {
    createForPhone(phone: $phone)
  }
}
''';

  static const String _loginMutation = r'''
mutation LoginOrSignup($phone: String!, $pinCode: String!) {
  loginOrSignup(phone: $phone, pinCode: $pinCode) {
    refreshToken
    token
  }
}
''';

  Future<TokenPairModel> fetchAnonymousToken() async {
    final result = await _client.query(
      QueryOptions(
        document: gql(_anonymousTokenQuery),
        fetchPolicy: FetchPolicy.noCache,
        cacheRereadPolicy: CacheRereadPolicy.ignoreAll,
      ),
    );

    if (result.hasException) {
      throw GraphqlRequestException(
        GraphQLErrorParser.messageFromException(result.exception!),
      );
    }

    final data = result.data?['anonymousToken'];
    if (data is! Map<String, dynamic>) {
      throw GraphqlRequestException('Invalid anonymous token response');
    }
    return TokenPairModel.fromGraphql(data);
  }

  Future<void> requestOtp({required String phone, required String anonymousToken}) async {
    final result = await _client.mutate(
      MutationOptions(
        document: gql(_otpMutation),
        variables: {'phone': phone},
        context: GraphQLClientFactory.authHeaders(anonymousToken),
        fetchPolicy: FetchPolicy.noCache,
      ),
    );

    if (result.hasException) {
      throw GraphqlRequestException(
        GraphQLErrorParser.messageFromException(result.exception!),
      );
    }
  }

  Future<TokenPairModel> loginOrSignup({required String phone, required String pinCode}) async {
    final result = await _client.mutate(
      MutationOptions(
        document: gql(_loginMutation),
        variables: {'phone': phone, 'pinCode': pinCode},
        fetchPolicy: FetchPolicy.noCache,
      ),
    );

    if (result.hasException) {
      throw GraphqlRequestException(
        GraphQLErrorParser.messageFromException(result.exception!),
      );
    }

    final data = result.data?['loginOrSignup'];
    if (data is! Map<String, dynamic>) {
      throw GraphqlRequestException('Invalid login response');
    }
    return TokenPairModel.fromGraphql(data);
  }
}
