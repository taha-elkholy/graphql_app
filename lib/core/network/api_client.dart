import 'package:dio/dio.dart';
import 'package:graphql_app/core/error/app_exception.dart';

class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  static const _graphQLPath = '/graphql';
  static const _timeoutMessage = 'The server took too long to respond.';
  static const _noConnectionMessage = 'Check your internet connection.';
  static const _genericMessage = 'Something went wrong. Please try again.';

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(Object? json) parse,
  }) {
    return _send(() async {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
      );
      return parse(response.data);
    });
  }

  /// GraphQL is a POST of the query and its variables to one endpoint. It can
  /// report errors with HTTP 200, so the body is checked for them too.
  Future<T> graphQL<T>(
    String query, {
    Map<String, dynamic>? variables,
    required T Function(Map<String, dynamic> data) parse,
  }) {
    return _send(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        _graphQLPath,
        data: {'query': query, 'variables': variables},
      );
      final body = response.data;
      final errorMessage = _backendMessage(body);
      if (errorMessage != null) throw AppException(errorMessage);
      return parse(body?['data'] as Map<String, dynamic>);
    });
  }

  Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw AppException(_dioErrorMessage(error));
    } on Object {
      throw const AppException(_genericMessage);
    }
  }

  String _dioErrorMessage(DioException error) {
    final backendMessage = _backendMessage(error.response?.data);
    if (backendMessage != null) return backendMessage;

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => _timeoutMessage,
      DioExceptionType.connectionError => _noConnectionMessage,
      _ => _genericMessage,
    };
  }

  /// REST errors come as {"error": "..."}, GraphQL errors as
  /// {"errors": [{"message": "..."}]}.
  String? _backendMessage(Object? body) {
    return switch (body) {
      {'error': final String message} => message,
      {'errors': [{'message': final String message}, ...]} => message,
      _ => null,
    };
  }
}
