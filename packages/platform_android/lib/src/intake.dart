/// Files from outside (`dokki/intake`): shared to dokki by another app, or
/// picked with the phone's own file picker. Pictures and PDFs; a PDF's
/// pages come as pictures, drawn in a process that holds none of the
/// vault's keys.
library;

import 'dart:async';

import 'package:flutter/services.dart';

import 'error_boundary.dart';

/// A file that was handed to dokki and not read yet.
final class NativeIncoming {
  const NativeIncoming({required this.id, required this.name});

  final String id;

  /// What the other app calls it, if it says.
  final String? name;
}

/// What a file turned out to be: a picture at [path], or a PDF.
final class NativeOpened {
  const NativeOpened({required this.path, required this.size}) : pages = null;

  const NativeOpened.pdf(int this.pages) : path = null, size = 0;

  /// The plaintext copy in the app's cache; [NativeIntake.drop] deletes it.
  final String? path;
  final int size;

  /// How many pages a PDF has; `null` for a picture.
  final int? pages;
}

final class NativeIntake {
  NativeIntake() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'arrived') {
        _arrived.add(null);
      }
    });
  }

  static const MethodChannel _channel = MethodChannel('dokki/intake');

  final _arrived = StreamController<void>.broadcast();

  /// Another app shared something; it is in [waiting].
  Stream<void> get arrivals => _arrived.stream;

  /// What was shared and not asked for yet. Each file is named only once.
  Future<List<NativeIncoming>> waiting() async =>
      _files(await guardChannel(() => _channel.invokeListMethod('waiting')));

  /// The phone's file picker, on pictures and PDFs; empty when the user
  /// backs out. Fails with `NO_PICKER` on a phone without one.
  Future<List<NativeIncoming>> pick({required bool several}) async => _files(
    await guardChannel(
      () => _channel.invokeListMethod('pick', {'several': several}),
    ),
  );

  List<NativeIncoming> _files(List<Object?>? files) => [
    for (final file in files ?? const <Object?>[])
      if (file case {'id': final String id})
        NativeIncoming(id: id, name: file['name'] as String?),
  ];

  /// Copies the file into the app's cache and says what it is. Fails with
  /// `PDF_LOCKED` when it needs a [password], `PDF_WRONG_PASSWORD`,
  /// `PDF_OTHER_LOCK`, `TOO_LARGE`, `UNREADABLE`, `GONE`, or
  /// `UNSUPPORTED_FORMAT` when it is neither a picture nor a PDF.
  Future<NativeOpened> open(String id, {String? password}) async {
    final opened = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('open', {
        'id': id,
        'password': password,
      }),
    );
    return switch (opened!) {
      {'pages': final int pages} => NativeOpened.pdf(pages),
      final picture => NativeOpened(
        path: picture['path']! as String,
        size: (picture['size']! as num).toInt(),
      ),
    };
  }

  /// Draws one page of an open PDF; answers with the JPEG's path. The
  /// caller deletes it.
  Future<String> page(String id, int index) async {
    final page = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('page', {
        'id': id,
        'index': index,
      }),
    );
    return page!['path']! as String;
  }

  /// The picture, or page [index] of a PDF, with [longest] pixels at most.
  Future<Uint8List> glance(String id, int index, {required int longest}) async {
    final bytes = await guardChannel(
      () => _channel.invokeMethod<Uint8List>('glance', {
        'id': id,
        'index': index,
        'longest': longest,
      }),
    );
    return bytes!;
  }

  /// Deletes what was copied of the file, and forgets it.
  Future<void> drop(String id) =>
      guardChannel(() => _channel.invokeMethod<void>('drop', {'id': id}));
}
