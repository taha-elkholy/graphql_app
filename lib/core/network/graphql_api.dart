import 'dart:async';
import 'dart:io';

import 'package:graphql/client.dart';
import 'package:graphql_app/core/error/app_exception.dart';
import 'package:graphql_app/core/error/error_messages.dart';

class GraphQLApi {
  const GraphQLApi(this._client);

  final GraphQLClient _client;

  Future<T> query<T>(
    String query, {
    Map<String, dynamic>? variables,
    bool forceRefresh = false,
    required T Function(Map<String, dynamic> data) parse,
  }) async {
    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(query),
          variables: variables ?? const {},
          // networkOnly skips the cache but still writes the answer into it,
          // so the next cacheFirst read gets the fresh copy.
          fetchPolicy: forceRefresh
              ? FetchPolicy.networkOnly
              : FetchPolicy.cacheFirst,
        ),
      );
      final exception = result.exception;
      if (exception != null) throw AppException(_messageFor(exception));
      return parse(result.data ?? const {});
    } on AppException {
      rethrow;
    } on Object {
      throw const AppException(ErrorMessages.generic);
    }
  }

  /// Which exception carries what was checked against graphql 5.2.4: a
  /// rejected query is a ServerException with the errors in its parsed
  /// response, no connection is a ServerException around a SocketException,
  /// and a timeout is an UnknownException around a TimeoutException.
  String _messageFor(OperationException exception) {
    final graphQLError = exception.graphqlErrors.firstOrNull;
    if (graphQLError != null) return graphQLError.message;

    return switch (exception.linkException) {
      ServerException(:final parsedResponse?)
          when parsedResponse.errors?.isNotEmpty ?? false =>
        parsedResponse.errors!.first.message,
      ServerException(originalException: SocketException()) =>
        ErrorMessages.noConnection,
      UnknownException(originalException: TimeoutException()) =>
        ErrorMessages.timeout,
      _ => ErrorMessages.generic,
    };
  }
}
