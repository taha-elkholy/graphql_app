import 'package:graphql_app/core/error/app_failure.dart';
import 'package:material_ui/material_ui.dart';

@immutable
sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Success<T>;
  const factory Result.failed(AppFailure failure) = Failed<T>;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppFailure failure) onError,
  }) {
    return switch (this) {
      Success(:final data) => onSuccess(data),
      Failed(:final failure) => onError(failure),
    };
  }
}

@immutable
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

@immutable
final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final AppFailure failure;
}
