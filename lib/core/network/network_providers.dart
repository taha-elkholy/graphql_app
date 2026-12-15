import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/core/network/api_client.dart';

const _baseUrl = 'https://rickandmortyapi.com';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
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

/// On, every request goes over GraphQL; off, over REST.
final useGraphQLProvider = NotifierProvider<UseGraphQLNotifier, bool>(
  UseGraphQLNotifier.new,
);

class UseGraphQLNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}
