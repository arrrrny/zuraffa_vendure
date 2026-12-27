import 'dart:io';

import 'package:api_summary/api_summary.dart';

/// Extracts (or checks) the package's public API surface with the canonical
/// `api_summary` tool, so the golden stays aligned with it.
///
/// The surface is the package's public API as `api_summary` renders it in the
/// text format, whose golden is `api.txt`. A changed member, signature or
/// removed declaration is drift, not just a renamed top-level name.
///
/// The golden lives in `api.txt`; `--check` compares and exits `1` on drift.
///
/// ```bash
/// dart run tool/extract_api.dart            # print the surface
/// dart run tool/extract_api.dart --check    # compare with api.txt
/// ```
Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final extracted = await extractApiSurface();

  if (!check) {
    stdout.write(extracted);
    return;
  }

  final goldenFile = File('api.txt');
  if (!goldenFile.existsSync()) {
    stderr.writeln(
      'api.txt is missing; regenerate with '
      '`dart run tool/extract_api.dart > api.txt`.',
    );
    exitCode = 1;
    return;
  }
  final golden = goldenFile.readAsStringSync();
  if (golden == extracted) {
    stdout.writeln('api.txt matches the public surface.');
    return;
  }
  final expectedLines = golden.split('\n').toSet();
  final actualLines = extracted.split('\n').toSet();
  final removed = expectedLines
      .difference(actualLines)
      .where((line) => line.isNotEmpty);
  final added = actualLines
      .difference(expectedLines)
      .where((line) => line.isNotEmpty);
  stderr.writeln('api.txt drift:');
  for (final line in removed.take(20)) {
    stderr.writeln('  - $line');
  }
  if (removed.length > 20) {
    stderr.writeln('  ... (${removed.length - 20} more removed lines)');
  }
  for (final line in added.take(20)) {
    stderr.writeln('  + $line');
  }
  if (added.length > 20) {
    stderr.writeln('  ... (${added.length - 20} more added lines)');
  }
  stderr.writeln('Regenerate with `dart run tool/extract_api.dart > api.txt`.');
  exitCode = 1;
}

/// The package's public API surface as `api_summary` renders it (text format,
/// the `api.txt` golden), via the canonical `api_summary` extractor.
Future<String> extractApiSurface() async {
  final package = await apiSummary(Directory.current.path);
  return ApiSummaryFormat.text.format(package);
}
