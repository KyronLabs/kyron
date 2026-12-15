import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/widgets/app_drawer.dart';
import 'package:kyron_app/widgets/view_once.dart';

void main() {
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
