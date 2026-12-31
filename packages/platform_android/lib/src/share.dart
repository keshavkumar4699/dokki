/// The share sheet and the Downloads copy (§7.1 "export output"):
/// `dokki/vault_share`.
///
/// One plaintext file in the share cache, served to the app the user
/// picks through the plugin's own `FileProvider`. Nothing is copied to a
/// second cache, so the share cache is the only place plaintext exists.
library;

import 'package:flutter/services.dart';

import 'error_boundary.dart';

/// What the chooser reported when it closed.
final class ShareOutcome {
  const ShareOutcome({required this.chosenComponent});

  /// `package/activity` of the receiving app, or `null` when the sheet was
  /// dismissed without picking one (the file can go right away).
  final String? chosenComponent;

  bool get delivered => chosenComponent != null;
}

final class NativeShare {
  const NativeShare();

  static const MethodChannel _channel = MethodChannel('dokki/vault_share');

  /// Absolute path of the directory the provider serves
  /// (`<cache>/export_tmp`); the Dart share cache must live exactly there.
  Future<String> cacheDirectory() async {
    final path = await guardChannel(
      () => _channel.invokeMethod<String>('cacheDirectory'),
    );
    return path!;
  }

  /// Opens the system chooser for [path] (which must be inside
  /// [cacheDirectory]) and returns when it closes. The receiver may still
  /// be reading the file at that point; discard it later, not here.
  Future<ShareOutcome> shareFile({
    required String path,
    required String mimeType,
    String? text,
    String? subject,
  }) => shareFiles(
    paths: [path],
    mimeType: mimeType,
    text: text,
    subject: subject,
  );

  /// [shareFile] for several files at once (`ACTION_SEND_MULTIPLE`) —
  /// an ID's two sides, a document's pages as images. One file goes as
  /// a plain `ACTION_SEND`, which more apps accept.
  ///
  /// [text] goes along as the caption or the mail's body, [subject] as
  /// the mail's subject; an app that takes only files ignores both.
  Future<ShareOutcome> shareFiles({
    required List<String> paths,
    required String mimeType,
    String? text,
    String? subject,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMethod<Map<Object?, Object?>>('shareFile', {
        'paths': paths,
        'mimeType': mimeType,
        'text': ?text,
        'subject': ?subject,
      }),
    );
    return ShareOutcome(chosenComponent: result?['chosen'] as String?);
  }

  /// Words alone, through the same chooser: telling someone about the app.
  Future<ShareOutcome> shareText(String text) async {
    final result = await guardChannel(
      () => _channel.invokeMethod<Map<Object?, Object?>>('shareText', {
        'text': text,
      }),
    );
    return ShareOutcome(chosenComponent: result?['chosen'] as String?);
  }

  /// Copies [path] (a share-cache file) into the user's Downloads
  /// through MediaStore and answers with the name it landed under. No
  /// storage permission: MediaStore owns the destination.
  Future<String> saveToDownloads({
    required String path,
    required String displayName,
    required String mimeType,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMethod<Map<Object?, Object?>>('saveToDownloads', {
        'path': path,
        'displayName': displayName,
        'mimeType': mimeType,
      }),
    );
    return (result?['name'] as String?) ?? displayName;
  }
}
