import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/screens/splash_screen.dart';
import 'package:kyron_app/widgets/app_logo.dart';

/// The splash: the mark breathes while the app finds its bearings. It
/// appears, vanishes, and appears again, and never settles.
void main() {
  testWidgets('the mark appears, vanishes, and appears again', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    double opacity() => tester
        .widget<FadeTransition>(
          // The route's own transition is a fade too; this one is the mark's.
          find.byWidgetPredicate(
            (w) => w is FadeTransition && w.child is AppLogo,
          ),
        )
        .opacity!
        .value;

    // Rising out of the ground it sits on.
    expect(opacity(), lessThan(0.1));

    await tester.pump(const Duration(milliseconds: 700));
    expect(opacity(), greaterThan(0.9));

    // And gone again, with nothing stopping it.
    await tester.pump(const Duration(milliseconds: 700));
    expect(opacity(), lessThan(0.1));

    // The next breath is already on its way: it never settles.
    await tester.pump(const Duration(milliseconds: 350));
    expect(opacity(), greaterThan(0.2));
  });
}
