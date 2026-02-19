import 'package:graphql_flutter/graphql_flutter.dart';

class GraphQLClientFactory {
  GraphQLClientFactory({required this.authEndpoint, required this.profileEndpoint});

  final String authEndpoint;
  final String profileEndpoint;

  GraphQLClient createAuthClient() {
    return _buildClient(authEndpoint);
  }

  GraphQLClient createProfileClient() {
    return _buildClient(profileEndpoint);
  }

  GraphQLClient _buildClient(String uri) {
    final link = HttpLink(uri);
    return GraphQLClient(
      link: link,
      cache: GraphQLCache(store: InMemoryStore()),
      defaultPolicies: DefaultPolicies(
        query: Policies(
          fetch: FetchPolicy.noCache,
          cacheReread: CacheRereadPolicy.ignoreAll,
        ),
        mutate: Policies(fetch: FetchPolicy.noCache),
      ),
    );
  }

  static Context authHeaders(String token) {
    return Context.fromList([
      HttpLinkHeaders(headers: {'Authorization': 'Bearer $token'}),
    ]);
  }
}
