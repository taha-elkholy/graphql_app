import 'package:equatable/equatable.dart';
import 'package:graphql_app/core/error/app_exception.dart';

class AppFailure extends Equatable {
  const AppFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

extension AppExceptionToFailure on AppException {
  AppFailure toFailure() => AppFailure(message);
}
