import 'dart:io';

import 'package:test/test.dart';

import '../tool/extract_api.dart';

void main() {
  test('api.txt matches the exported public surface', () async {
    final extracted = await extractApiSurface();
    final golden = File('api.txt').readAsStringSync();
    expect(extracted, golden);
  });
}
