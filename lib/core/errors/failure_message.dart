import 'package:travelsplit/core/errors/app_failure.dart';

String failureMessage(Object error) {
  if (error is AppFailure) {
    return error.message;
  }
  return error.toString();
}
