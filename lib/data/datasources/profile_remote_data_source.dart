import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/graphql/graphql_client_factory.dart';
import '../../core/graphql/graphql_error_parser.dart';
import '../../core/graphql/graphql_exceptions.dart';
import '../models/profile_model.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource({required GraphQLClient client}) : _client = client;

  final GraphQLClient _client;

  static const String _profileQuery = r'''
query Profile {
  profile {
    addressLine
    birthDate
    email
    firstName
    gender
    id
    imageUrl
    language
    lastName
    patronymic
    phone
    username
  }
}
''';

  Future<ProfileModel> fetchProfile({required String accessToken}) async {
    final result = await _client.query(
      QueryOptions(
        document: gql(_profileQuery),
        fetchPolicy: FetchPolicy.noCache,
        cacheRereadPolicy: CacheRereadPolicy.ignoreAll,
        context: GraphQLClientFactory.authHeaders(accessToken),
      ),
    );

    if (result.hasException) {
      throw GraphqlRequestException(
        GraphQLErrorParser.messageFromException(result.exception!),
      );
    }

    final data = result.data?['profile'];
    if (data is! Map<String, dynamic>) {
      throw GraphqlRequestException('Invalid profile response');
    }
    return ProfileModel.fromGraphql(data);
  }
}
