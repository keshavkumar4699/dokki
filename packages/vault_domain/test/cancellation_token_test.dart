/// `CancellationToken`: cooperative cancellation plus the listener hook
/// that lets work outside Dart (a native pipeline job) hear about it.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  test('starts live and throws only once cancelled', () {
    final token = CancellationToken();
    expect(token.isCancelled, isFalse);
    token
      ..throwIfCancelled()
      ..cancel();
    expect(token.isCancelled, isTrue);
    expect(token.throwIfCancelled, throwsA(isA<OperationCancelledException>()));
  });

  test('listeners run once, on the first cancel, in registration order', () {
    final token = CancellationToken();
    final calls = <String>[];
    token
      ..onCancel(() => calls.add('a'))
      ..onCancel(() => calls.add('b'))
      ..cancel()
      ..cancel();
    expect(calls, ['a', 'b']);
  });

  test('a listener registered after cancellation runs immediately', () {
    final token = CancellationToken()..cancel();
    var ran = false;
    token.onCancel(() => ran = true);
    expect(ran, isTrue);
  });

  test('an unregistered listener never runs', () {
    final token = CancellationToken();
    var ran = false;
    final unregister = token.onCancel(() => ran = true);
    unregister();
    token.cancel();
    expect(ran, isFalse);
  });
}
