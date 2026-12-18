import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/widgets/kyron_progress_bar.dart';

void main() {
  testWidgets('both caps survive partial and moving progress', (tester) async {
    for (final value in <double?>[0, .01, .5, 1, null]) {
      await tester.pumpWidget(MaterialApp(
        home: Center(child: KyronProgressBar(value: value, minHeight: 10)),
      ));
      await tester.pump(const Duration(milliseconds: 180));
      final layers = tester.widgetList<DecoratedBox>(find.descendant(
        of: find.byType(KyronProgressBar),
        matching: find.byType(DecoratedBox),
      ));
      expect(layers.length, value == 0 ? 1 : 2);
      for (final layer in layers) {
        final box = layer.decoration as BoxDecoration;
        expect(box.borderRadius, KyronProgressBar.caps);
        expect(KyronProgressBar.caps.topLeft.x, greaterThanOrEqualTo(5));
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
