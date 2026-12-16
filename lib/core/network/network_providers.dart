import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gql/ast.dart';
import 'package:graphql/client.dart';
import 'package:graphql_app/core/network/api_client.dart';
import 'package:graphql_app/core/network/graphql_api.dart';

const _baseUrl = 'https://rickandmortyapi.com';
const _graphQLUrl = '$_baseUrl/graphql';
const _timeout = Duration(seconds: 15);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
    ),
  );
  // Prints every request, so a screen's REST calls can be counted against
  // its single GraphQL call.
  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          debugPrint('${options.method} ${options.uri}');
          handler.next(options);
        },
      ),
    );
  }
  return dio;
});

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);

final graphQLClientProvider = Provider<GraphQLClient>((ref) {
  final httpLink = HttpLink(_graphQLUrl);
  return GraphQLClient(
    link: kDebugMode ? _logLink.concat(httpLink) : httpLink,
    // Lives in memory only, so it is empty again every time the app starts.
    cache: GraphQLCache(store: InMemoryStore()),
    queryRequestTimeout: _timeout,
  );
});

// Only a request that misses the cache reaches the link, so a cache hit
// prints nothing.
final _logLink = Link.function((request, [forward]) {
  final operationName = request.operation.document.definitions
      .whereType<OperationDefinitionNode>()
      .firstOrNull
      ?.name
      ?.value;
  debugPrint('POST $_graphQLUrl $operationName');
  return forward!(request);
});

final graphQLApiProvider = Provider<GraphQLApi>(
  (ref) => GraphQLApi(ref.watch(graphQLClientProvider)),
);

/// On, every request goes over GraphQL; off, over REST.
final useGraphQLProvider = NotifierProvider<UseGraphQLNotifier, bool>(
  UseGraphQLNotifier.new,
);

class UseGraphQLNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}
