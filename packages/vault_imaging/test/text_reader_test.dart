/// `TextReaderImpl` over a fake bridge (2026-12-28): the lines come back
/// whole, and a reading nobody waits for any more is called off.
library;

import 'dart:async';

import 'package:platform_android/platform_android.dart';
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_imaging/vault_imaging.dart';

final class _Handle implements BlobHandle {
  const _Handle();

  @override
  String get token => 'b1';

  @override
  int? get plaintextSize => null;
}

final class _Files implements SealedBlobFiles {
  @override
  Future<SealedInput> resolve(BlobHandle handle) async =>
      SealedInput(path: '/vault/blobs/${handle.token}', purpose: 1);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _Bridge implements ImagingBridge {
  final started = <(String, int, int)>[];
  final stopped = <int>[];
  Completer<List<ReadLineResult>> answer = Completer();

  @override
  Future<List<ReadLineResult>> readText({
    required String inputPath,
    required int purpose,
    required int jobId,
  }) {
    started.add((inputPath, purpose, jobId));
    return answer.future;
  }

  @override
  Future<void> cancelJob(int jobId) async {
    stopped.add(jobId);
    answer.completeError(const NativeCancelled());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late _Bridge bridge;
  late TextReaderImpl reader;

  setUp(() {
    bridge = _Bridge();
    reader = TextReaderImpl(bridge: bridge, files: _Files());
  });

  test('a line comes back with its signs and its place', () async {
    bridge.answer.complete([
      ReadLineResult.fromMap(const {
        'text': 'A1',
        'sure': [0.9, 0.6],
        'rivals': '4I',
        'rivalSure': [0.05, 0.3],
        'at': [0.2, 0.8],
        'place': [0.1, 0.2, 0.5, 0.21, 0.5, 0.25, 0.1, 0.24],
      }),
    ]);

    final line = (await reader.read(const _Handle())).okOrNull!.single;

    expect(bridge.started.single.$1, '/vault/blobs/b1');
    expect(bridge.started.single.$2, 1);
    expect(line.text, 'A1');
    expect(line.sure, [0.9, 0.6]);
    expect(line.rivals, '4I');
    expect(line.rivalSure, [0.05, 0.3]);
    expect(line.at, [0.2, 0.8]);
    expect(line.place.topRight, const PointN(0.5, 0.21));
    expect(line.place.bottomLeft, const PointN(0.1, 0.24));
  });

  test(
    'a picture without writing has no lines, and that is no error',
    () async {
      bridge.answer.complete(const []);
      expect((await reader.read(const _Handle())).okOrNull, isEmpty);
    },
  );

  test('calling it off stops the job in Kotlin', () async {
    final cancel = CancellationToken();
    final reading = reader.read(const _Handle(), cancel: cancel);
    await pumpEventQueue();
    cancel.cancel();

    expect((await reading).errOrNull, isA<OperationCancelled>());
    expect(bridge.stopped, [bridge.started.single.$3]);

    // Called off before it began, it never does.
    expect(
      (await reader.read(const _Handle(), cancel: cancel)).errOrNull,
      isA<OperationCancelled>(),
    );
    expect(bridge.started, hasLength(1));
  });

  test('its jobs never carry the number of an edit', () async {
    // Kotlin keeps one list of jobs to stop, and edits count up from 1.
    bridge.answer.complete(const []);
    await reader.read(const _Handle());
    await reader.read(const _Handle());
    final ids = [for (final (_, _, id) in bridge.started) id];
    expect(ids.toSet(), hasLength(2));
    expect(ids, everyElement(isNegative));
  });
}
