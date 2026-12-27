import 'package:test/test.dart';

import 'package:zuraffa_ci/api_summary/api_summary.dart'
    show expectApiSummaryClean;

void main() {
  test('api.txt matches the exported public surface', expectApiSummaryClean);
}
