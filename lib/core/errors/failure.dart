enum FailureKind { unexpected, validation, permission, connection, storage }

final class Failure {
  const Failure({
    required this.message,
    this.kind = FailureKind.unexpected,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final FailureKind kind;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'Failure(kind: $kind, message: $message)';
}
