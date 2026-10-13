/// APK size regression gate (§16 R9, §17 Phase 8): fails when a built
/// artifact is larger than its budget in `tool/apk_size_budget.json`.
///
/// The budget names the artifact it applies to (a per-ABI release APK,
/// so a fat multi-ABI build is never compared against a split one) and
/// the byte ceiling. Raise the ceiling deliberately, in the same change
/// that grows the app, with a line in the README saying why.
///
/// Usage: `dart run tool/check_apk_size.dart [path/to/apk]`
library;

import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final budget =
      jsonDecode(await File('tool/apk_size_budget.json').readAsString())
          as Map<String, Object?>;
  final path = args.isNotEmpty ? args.first : budget['artifact'] as String;
  final maxBytes = budget['maxBytes'] as int;
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln(
      'apk size: $path not found — build it first '
      '(flutter build apk --release --split-per-abi)',
    );
    exitCode = 2;
    return;
  }
  final size = await file.length();
  final pct = (100 * size / maxBytes).toStringAsFixed(1);
  final mark = size <= maxBytes ? 'ok' : 'FAIL';
  stdout.writeln(
    '$mark $path: ${_mib(size)} of ${_mib(maxBytes)} budget ($pct%)',
  );
  if (size > maxBytes) {
    stderr.writeln(
      'APK SIZE GATE FAILED: over budget by ${_mib(size - maxBytes)}. '
      'If the growth is intended, raise maxBytes in tool/apk_size_budget.json '
      'and say why in the README.',
    );
    exitCode = 1;
  }
}

String _mib(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MiB';
