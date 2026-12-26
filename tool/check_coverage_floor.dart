import 'dart:io';

/// Enforces a ratchet-only line-coverage floor over `lib/`.
///
/// Reads the floor from `coverage-floor.txt` (its last non-comment line is
/// the percentage), reads `coverage/lcov.info`, excludes generated files
/// (`*.g.dart`, `*.zorphy.dart`, `*.g.theme.dart`), and exits non-zero when
/// the lcov report is missing, has `total == 0`, or the measured coverage
/// falls below the floor.
///
/// ```bash
/// dart test --coverage=coverage -j 2
/// dart run coverage:format_coverage --lcov --in=coverage \
///   --out=coverage/lcov.info --report-on=lib \
///   --packages=.dart_tool/package_config.json --check-ignore
/// dart run tool/check_coverage_floor.dart
/// ```
const _generatedSuffixes = ['.g.dart', '.zorphy.dart', '.g.theme.dart'];

void main(List<String> args) {
  final floorFile = File('coverage-floor.txt');
  if (!floorFile.existsSync()) {
    stderr.writeln('coverage-floor.txt is missing.');
    exitCode = 1;
    return;
  }
  final floor = _readFloor(floorFile);
  if (floor == null) {
    stderr.writeln('coverage-floor.txt has no numeric floor line.');
    exitCode = 1;
    return;
  }

  final report = File('coverage/lcov.info');
  if (!report.existsSync()) {
    stderr.writeln(
      'coverage/lcov.info is missing: run the coverage command '
      'in the tool doc before this check.',
    );
    exitCode = 1;
    return;
  }

  var found = 0;
  var hit = 0;
  final perFile = <String, (int, int)>{};
  String? current;
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3);
      continue;
    }
    if (!line.startsWith('DA:') || current == null) continue;
    if (!_isLibPath(current) || _isGenerated(current)) continue;
    final parts = line.substring(3).split(',');
    final count = int.parse(parts[1]);
    found++;
    final previous = perFile[current] ?? (0, 0);
    if (count > 0) {
      hit++;
      perFile[current] = (previous.$1 + 1, previous.$2 + 1);
    } else {
      perFile[current] = (previous.$1 + 1, previous.$2);
    }
  }

  if (found == 0) {
    stderr.writeln('No lib/ records in coverage/lcov.info (total == 0).');
    exitCode = 1;
    return;
  }

  final percent = hit / found * 100;
  final entries = perFile.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  for (final entry in entries) {
    final (fileFound, fileHit) = entry.value;
    final filePercent = fileFound == 0 ? 0 : fileHit / fileFound * 100;
    stdout.writeln(
      '${filePercent.toStringAsFixed(1).padLeft(5)}%  '
      '${entry.key.replaceAll(RegExp(r'^.*/lib/'), 'lib/')} '
      '($fileHit/$fileFound)',
    );
  }
  stdout.writeln(
    'lib line coverage: ${percent.toStringAsFixed(2)}% ($hit/$found), '
    'floor ${floor.toStringAsFixed(2)}%',
  );
  if (percent < floor) {
    stderr.writeln('Below the ${floor.toStringAsFixed(2)}% floor.');
    exitCode = 1;
  }
}

double? _readFloor(File file) {
  final lines = file
      .readAsLinesSync()
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('#'))
      .toList();
  for (final line in lines.reversed) {
    final value = double.tryParse(line);
    if (value != null) return value;
  }
  return null;
}

bool _isLibPath(String path) =>
    path.contains('/lib/') || path.startsWith('lib/');

bool _isGenerated(String path) => _generatedSuffixes.any(path.endsWith);
