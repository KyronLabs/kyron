import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/widgets/app_drawer.dart';
import 'package:kyron_app/widgets/view_once.dart';

void main() {
  testWidgets('verification particles stay continuous at the loop seam',
      (tester) async {
    await tester.pumpWidget(const SwirlingSpeckles(seed: 'verification'));
    await tester.pump();

    _Dots sample() {
      final paint = tester.widget<CustomPaint>(find.byType(CustomPaint));
      final dots = _Dots();
      paint.painter!.paint(dots, const Size(100, 56));
      return dots;
    }

    await tester.pump(const Duration(milliseconds: 35999));
    final before = sample();
    await tester.pump(const Duration(milliseconds: 2));
    final after = sample();
    expect(before.positions, hasLength(18));
    for (var i = 0; i < before.positions.length; i++) {
      final delta = before.positions[i] - after.positions[i];
      expect(delta.distance, lessThan(.1));
      expect(before.opacity[i], closeTo(after.opacity[i], .01));
    }
  });

  testWidgets('ticks past two cycles, then rests on close', (tester) async {
    final drawer = GlobalKey<AppDrawerState>();
    await tester.pumpWidget(MaterialApp(
        home: AppDrawer(
            key: drawer,
            enableGesture: true,
            drawerContent: const SwirlingSpeckles(seed: 'verification'),
            child: const Scaffold())));
    await tester.pumpAndSettle();
    drawer.currentState!.openDrawer();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 74));
    expect(tester.binding.hasScheduledFrame, isTrue);
    drawer.currentState!.closeDrawer();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}

class _Dots extends Fake implements Canvas {
  final positions = <Offset>[];
  final opacity = <double>[];

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    positions.add(c);
    opacity.add(paint.color.a);
  }
}
