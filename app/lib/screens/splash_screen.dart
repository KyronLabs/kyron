import 'package:flutter/material.dart';

import '../widgets/app_logo.dart';
import '../widgets/gradient_scaffold.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    // The mark breathes: it appears, then vanishes into the ground it came
    // from, and appears again, for as long as the splash is up. A single
    // fade-in that settles reads as a frozen frame; the loop is what says
    // somebody is home.
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    // NO automatic navigation - RootScreen handles navigation
    // This prevents the "unmounted widget" error
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: Center(
        child: FadeTransition(
          opacity: _ctrl.drive(CurveTween(curve: Curves.easeInOut)),
          child: const AppLogo.silhouette(size: 84),
        ),
      ),
    );
  }
}
