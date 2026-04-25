// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../config/app_theme.dart';
import '../widgets/glowly_logo.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late AnimationController _dotsCtrl;
  late Animation<double> _scale;
  late Animation<double> _fade;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(
        duration: const Duration(milliseconds: 1000), vsync: this);
    _dotsCtrl = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);

    _scale = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn)));
    _slide = Tween<double>(begin: 40.0, end: 0.0).animate(CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut)));

    _logoCtrl.forward().then((_) => _dotsCtrl.repeat());
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    await auth.checkAuthStatus();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) =>
          auth.isAuthenticated ? const MainScreen() : const LoginScreen(),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 600),
    ));
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.headerGradient),
          child: Stack(children: [
            // Decorative circles
            Positioned(
                top: -80,
                right: -80,
                child: _deco(220, Colors.white.withOpacity(0.06))),
            Positioned(
                bottom: -100,
                left: -80,
                child: _deco(280, Colors.white.withOpacity(0.05))),
            Positioned(
                top: 200,
                left: -30,
                child: _deco(100, Colors.white.withOpacity(0.04))),
            Positioned(
                bottom: 200,
                right: -20,
                child: _deco(80, Colors.white.withOpacity(0.04))),
            Center(
              child: AnimatedBuilder(
                animation: _logoCtrl,
                builder: (_, __) => Opacity(
                  opacity: _fade.value,
                  child: Transform.translate(
                    offset: Offset(0, _slide.value),
                    child: Transform.scale(
                      scale: _scale.value,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const GlowlyLogo(size: 96),
                        const SizedBox(height: 64),
                        // Animated dots
                        AnimatedBuilder(
                          animation: _dotsCtrl,
                          builder: (_, __) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              final t =
                                  ((_dotsCtrl.value * 3) - i).clamp(0.0, 1.0);
                              final pulse = Curves.easeInOut
                                  .transform(t < 0.5 ? t * 2 : (1 - t) * 2);
                              return Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                width: 8 + pulse * 4,
                                height: 8 + pulse * 4,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white
                                      .withOpacity(0.4 + pulse * 0.6),
                                ),
                              );
                            }),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            // Version
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _fade,
                builder: (_, __) => Opacity(
                  opacity: _fade.value,
                  child: const Text('v3.0.0',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _deco(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}
