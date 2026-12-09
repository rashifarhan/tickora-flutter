import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';

void main() {
  test('classifies widths by Material window size class', () {
    expect(AppBreakpoints.classOf(320), WindowClass.compact);
    expect(AppBreakpoints.classOf(599.9), WindowClass.compact);
    expect(AppBreakpoints.classOf(600), WindowClass.medium);
    expect(AppBreakpoints.classOf(839.9), WindowClass.medium);
    expect(AppBreakpoints.classOf(840), WindowClass.expanded);
    expect(AppBreakpoints.classOf(1280), WindowClass.expanded);
  });
}
