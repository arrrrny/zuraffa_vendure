import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('api.txt matches the exported public surface', () {
    final result = Process.runSync(Platform.resolvedExecutable, <String>[
      'run',
      'tool/extract_api.dart',
      '--check',
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
