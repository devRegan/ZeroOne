import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/core/errors/failure.dart';
import 'package:maker_hub/core/errors/result.dart';

void main() {
  test('fold calls the success handler with the typed value', () {
    const result = Success<int>(42);

    final message = result.fold(
      onSuccess: (value) => 'value: $value',
      onFailure: (failure) => failure.message,
    );

    expect(message, 'value: 42');
  });

  test('fold calls the failure handler with the typed failure', () {
    const failure = Failure(
      message: 'Not allowed',
      kind: FailureKind.permission,
    );
    const result = FailureResult<int>(failure);

    final message = result.fold(
      onSuccess: (value) => 'value: $value',
      onFailure: (error) => '${error.kind}: ${error.message}',
    );

    expect(message, 'FailureKind.permission: Not allowed');
  });
}
