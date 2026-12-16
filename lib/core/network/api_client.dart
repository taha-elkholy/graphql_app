import 'package:dio/dio.dart';
import 'package:graphql_app/core/error/app_exception.dart';
import 'package:graphql_app/core/error/error_messages.dart';

class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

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

  Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw AppException(_dioErrorMessage(error));
    } on Object {
      throw const AppException(ErrorMessages.generic);
    }
  }

  String _dioErrorMessage(DioException error) {
    final body = error.response?.data;
    if (body case {'error': final String message}) return message;

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ErrorMessages.timeout,
      DioExceptionType.connectionError => ErrorMessages.noConnection,
      _ => ErrorMessages.generic,
    };
  }
}
