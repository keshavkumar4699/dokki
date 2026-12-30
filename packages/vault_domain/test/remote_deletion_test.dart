/// The rule for deletions in the cloud (§9.8): a file goes only when every
/// phone has let go of the item and this phone has read all they wrote.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';

const _self = 'device-a';
const _phone = 'device-b';
const _tablet = 'device-c';

final _now = DateTime.utc(2026, 7);

DeviceRecord _device(DeviceId id, {DateTime? forgottenAt}) => DeviceRecord(
  id: id,
  label: '',
  isSelf: id == _self,
  createdAt: _now,
  forgottenAt: forgottenAt,
);

LogSegmentRecord _segment(DeviceId device, int seq, {bool applied = true}) =>
    LogSegmentRecord(
      deviceId: device,
      seq: seq,
      remoteName: segmentRemoteName(device, seq),
      opCount: 1,
      sealedAt: _now,
      appliedAt: applied ? _now : null,
    );

RemoteGarbage _file({Set<DeviceId> confirmedBy = const {}}) => RemoteGarbage(
  blobId: 'blob-1',
  assetId: 'page-1',
  entryId: 'entry-1',
  confirmedBy: confirmedBy,
);

/// Two phones, [_self] and [_phone], with everything read.
SharedLogView _view({
  List<DeviceRecord>? devices,
  List<LogSegmentRecord>? segments,
  Set<String>? listed,
  Set<DeletedEntity> unsent = const {},
}) {
  final held =
      segments ??
      [_segment(_self, 1), _segment(_phone, 1), _segment(_phone, 2)];
  return SharedLogView(
    self: _self,
    devices: devices ?? [_device(_self), _device(_phone)],
    segments: held,
    listedSegmentNames: listed ?? {for (final s in held) s.remoteName},
    unsentDeletions: unsent,
  );
}

void main() {
  test('alone, a phone needs nobody else', () {
    final view = _view(
      devices: [_device(_self)],
      segments: [_segment(_self, 1)],
    );
    expect(view.mayDelete(_file()), isTrue);
  });

  test('every other phone has to have the deletion, not just one', () {
    expect(_view().mayDelete(_file()), isFalse);
    expect(_view().mayDelete(_file(confirmedBy: {_phone})), isTrue);
    final three = _view(
      devices: [_device(_self), _device(_phone), _device(_tablet)],
    );
    expect(three.mayDelete(_file(confirmedBy: {_phone})), isFalse);
    expect(three.mayDelete(_file(confirmedBy: {_phone, _tablet})), isTrue);
  });

  test('a phone the user removed has no say, whatever is left of its log', () {
    final view = _view(
      devices: [
        _device(_self),
        _device(_phone, forgottenAt: _now),
      ],
      segments: [_segment(_self, 1), _segment(_phone, 3)],
    );
    expect(view.others, isEmpty);
    expect(view.mayDelete(_file()), isTrue);
  });

  test('a phone known from the log only by name still has a say', () {
    // It joined, and nothing else of it has arrived.
    final view = _view(segments: [_segment(_self, 1)]);
    expect(view.isComplete, isTrue);
    expect(view.mayDelete(_file()), isFalse);
  });

  group('nothing goes while something may be unread:', () {
    final confirmed = _file(confirmedBy: {_phone});

    void expectKept(SharedLogView view) {
      expect(view.isComplete, isFalse);
      expect(view.mayDelete(confirmed), isFalse);
    }

    test('a segment that was not replayed', () {
      expectKept(
        _view(
          segments: [
            _segment(_self, 1),
            _segment(_phone, 1),
            _segment(_phone, 2, applied: false),
          ],
        ),
      );
    });

    test("a gap in a phone's numbers", () {
      expectKept(
        _view(
          segments: [
            _segment(_self, 1),
            _segment(_phone, 1),
            _segment(_phone, 3),
          ],
        ),
      );
      expectKept(_view(segments: [_segment(_self, 1), _segment(_phone, 2)]));
    });

    test('a segment in the cloud that is not here', () {
      expectKept(
        _view(
          listed: {
            segmentRemoteName(_self, 1),
            segmentRemoteName(_phone, 1),
            segmentRemoteName(_phone, 2),
            segmentRemoteName(_tablet, 1),
          },
        ),
      );
    });

    test('a segment that is not in the cloud: this is not the backup it '
        'was, or its own log has not arrived', () {
      expectKept(
        _view(
          listed: {segmentRemoteName(_phone, 1), segmentRemoteName(_phone, 2)},
        ),
      );
      expectKept(_view(listed: const {}));
    });
  });

  test('a deletion that is not in the cloud yet keeps its own files only', () {
    final confirmed = _file(confirmedBy: {_phone});
    for (final deleted in <DeletedEntity>[
      (kind: TombstoneEntityKind.entry, id: 'entry-1'),
      (kind: TombstoneEntityKind.asset, id: 'page-1'),
    ]) {
      expect(_view(unsent: {deleted}).mayDelete(confirmed), isFalse);
    }
    expect(
      _view(
        unsent: {(kind: TombstoneEntityKind.entry, id: 'entry-2')},
      ).mayDelete(confirmed),
      isTrue,
    );
  });
}
