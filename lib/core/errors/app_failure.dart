/// Typed application failures for domain and data layers.
sealed class AppFailure {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// User input or business-rule validation failed.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause, this.field});

  final String? field;
}

/// Requested entity was not found.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message, {super.cause});
}

/// Persistence or I/O failed.
final class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.cause});
}

/// Unexpected or unclassified failure.
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure(super.message, {super.cause});
}
