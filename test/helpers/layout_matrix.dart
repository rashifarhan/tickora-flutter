import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// One window the app must work in: size, system text scale and brightness.
final class LayoutCase {
  const LayoutCase({
    required this.sizeName,
    required this.size,
    required this.textScale,
    required this.brightness,
  });

  final String sizeName;
  final Size size;
  final double textScale;
  final Brightness brightness;

  String get name => '$sizeName, text ${textScale}x, ${brightness.name}';
}

/// Window sizes from root rule 15: small and large phones, a landscape
/// phone, a tablet and a desktop window.
const Map<String, Size> layoutSizes = {
  'phone 320': Size(320, 640),
  'phone 390': Size(390, 844),
  'landscape phone': Size(844, 390),
  'tablet 768': Size(768, 1024),
  'desktop 1280': Size(1280, 800),
};

const List<double> layoutTextScales = [0.85, 1, 2];

/// Every combination of [layoutSizes], [layoutTextScales] and brightness.
List<LayoutCase> layoutMatrix() => [
  for (final MapEntry(key: sizeName, value: size) in layoutSizes.entries)
    for (final textScale in layoutTextScales)
      for (final brightness in Brightness.values)
        LayoutCase(
          sizeName: sizeName,
          size: size,
          textScale: textScale,
          brightness: brightness,
        ),
];

/// Runs [body] once per [LayoutCase] as its own widget test, with the window
/// size, text scale and system brightness applied. Each case fails on any
/// exception, including layout overflow.
void testLayoutMatrix(
  String description,
  Future<void> Function(WidgetTester tester, LayoutCase layout) body,
) {
  for (final layout in layoutMatrix()) {
    testWidgets('$description (${layout.name})', (tester) async {
      tester.view
        ..physicalSize = layout.size
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = layout.textScale
        ..platformBrightnessTestValue = layout.brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await body(tester, layout);

      expect(tester.takeException(), isNull);
    });
  }
}
