/// `UnlockSession`: lock gating with the phone's own authentication, no
/// timer — the vault stays open until the screen turns off or the user
/// locks it.
library;

import 'package:fake_async/fake_async.dart';
import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';

void main() {
  late FakeKeyManager keys;
  late UnlockSession session;

  setUp(() {
    keys = FakeKeyManager();
    session = UnlockSession(keyManager: keys);
  });

  tearDown(() => session.dispose());

  test('starts locked when a vault exists', () {
    expect(session.hasVault, isTrue);
    expect(session.isUnlocked, isFalse);
    expect(session.state, LockState.locked);
  });

  test('hasVault is false on a fresh install', () {
    final fresh = UnlockSession(keyManager: FakeKeyManager(hasVault: false));
    expect(fresh.hasVault, isFalse);
  });

  test('a dismissed prompt stays locked; a confirmed one opens', () async {
    final states = <LockState>[];
    final sub = session.states.listen(states.add);
    keys.promptAnswer = false;
    expect(unwrapErr(await session.unlock()), isA<OperationCancelled>());
    expect(session.isUnlocked, isFalse);
    keys.promptAnswer = true;
    unwrap(await session.unlock());
    expect(session.isUnlocked, isTrue);
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(states.last, LockState.unlocked);
  });

  test('a lost device key is recovered with the words, not anything '
      'else', () async {
    keys.invalidated = true;
    expect(
      unwrapErr(await session.unlock()),
      const KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
    );
    expect(
      unwrapErr(await session.recover('wrong words entirely here now')),
      isA<AuthenticationFailed>(),
    );
    expect(session.isUnlocked, isFalse);
    unwrap(await session.recover(keys.passphrase));
    expect(session.isUnlocked, isTrue);
  });

  test('createVault leaves the vault unlocked', () async {
    final fresh = UnlockSession(keyManager: FakeKeyManager(hasVault: false));
    unwrap(await fresh.createVault(recoveryPassphrase: 'six words go here'));
    expect(fresh.hasVault, isTrue);
    expect(fresh.isUnlocked, isTrue);
  });

  test('time alone never locks: an hour later it is still open', () {
    fakeAsync((async) {
      session.unlock();
      async
        ..flushMicrotasks()
        ..elapse(const Duration(hours: 1));
      expect(session.isUnlocked, isTrue);
      expect(keys.lockCalls, 0);
    });
  });

  test('the screen turning off locks immediately', () {
    fakeAsync((async) {
      session.unlock();
      async.flushMicrotasks();
      session.platformLockSignal();
      async.flushMicrotasks();
      expect(session.isUnlocked, isFalse);
      expect(session.lastLockReason, LockReason.screenOff);
    });
  });

  test('lock() while already locked is a harmless no-op', () async {
    unwrap(await session.lock());
    expect(keys.lockCalls, 0);
  });
}
