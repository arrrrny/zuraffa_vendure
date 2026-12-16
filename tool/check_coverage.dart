import 'dart:io';

/// Enforces a line-coverage floor over the v8 commerce surface.
///
/// Reads the lcov report `dart test --coverage` produced, keeps only the
/// records under `lib/src/v8/commerce/` and `lib/src/v8/testing/`, and exits
/// `1` when the covered-line percentage is below the floor.
///
/// ```bash
/// dart test --coverage=coverage test/v8/commerce
/// dart run coverage:format_coverage --lcov --in=coverage \
///   --out=coverage/lcov.info --packages=.dart_tool/package_config.json \
///   --report-on=lib
/// dart run tool/check_coverage.dart 80
/// ```
void main(List<String> args) {
  final floor = args.isEmpty ? 80.0 : double.parse(args.first);
  final report = File('coverage/lcov.info');
  if (!report.existsSync()) {
    stderr.writeln(
      'coverage/lcov.info is missing: run the coverage command in the '
      'tool doc before this check.',
    );
    exitCode = 1;
    return;
  }

  var found = 0;
  var hit = 0;
  final perFile = <String, ({int found, int hit})>{};
  String? current;
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3);
      continue;
    }
    if (!line.startsWith('DA:') || current == null) continue;
    if (!_isCommercePath(current)) continue;
    final parts = line.substring(3).split(',');
    final count = int.parse(parts[1]);
    found++;
    final previous = perFile[current] ?? (found: 0, hit: 0);
    if (count > 0) {
      hit++;
      perFile[current] = (found: previous.found + 1, hit: previous.hit + 1);
    } else {
      perFile[current] = (found: previous.found + 1, hit: previous.hit);
    }
  }

  if (found == 0) {
    stderr.writeln('No commerce records in coverage/lcov.info.');
    exitCode = 1;
    return;
  }

  final percent = hit / found * 100;
  final entries = perFile.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  for (final entry in entries) {
    final (found: fileFound, hit: fileHit) = entry.value;
    final filePercent = fileFound == 0 ? 0 : fileHit / fileFound * 100;
    stdout.writeln(
      '${filePercent.toStringAsFixed(1).padLeft(5)}%  '
      '${entry.key.replaceAll(RegExp(r'^.*/lib/'), 'lib/')} '
      '($fileHit/$fileFound)',
    );
  }
  stdout.writeln(
    'commerce line coverage: ${percent.toStringAsFixed(1)}% ($hit/$found)',
  );
  if (percent < floor) {
    stderr.writeln('Below the ${floor.toStringAsFixed(1)}% floor.');
    exitCode = 1;
  }
}

bool _isCommercePath(String path) =>
    !path.endsWith('.zorphy.dart') &&
    (path.contains('/lib/src/v8/commerce/') ||
        path.contains('/lib/src/v8/testing/'));
