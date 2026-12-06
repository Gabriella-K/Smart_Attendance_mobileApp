import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_theme.dart';
import '../core/navigation.dart';
import '../services/auth_service.dart';
import 'auth/login_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _spin;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _taglineFade;
  late final Animation<double> _innerTurns;

  static const _outerRing = AssetImage('assets/images/logo_ring_outer.png');
  static const _innerRing = AssetImage('assets/images/logo_ring_inner.png');
  static const _qr = AssetImage('assets/images/logo_qr.png');

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 4));

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack)),
    );
    _logoFade = CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.3, curve: Curves.easeIn));
    _taglineFade = CurvedAnimation(parent: _intro, curve: const Interval(0.85, 1.0, curve: Curves.easeOut));
    _innerTurns = Tween<double>(begin: 0, end: -1).animate(_spin);

    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    await Future.wait([
      precacheImage(_outerRing, context),
      precacheImage(_innerRing, context),
      precacheImage(_qr, context),
      GoogleFonts.pendingFonts([GoogleFonts.luckiestGuy()]),
    ]);
    if (!mounted) return;

    _intro.forward();
    _spin.repeat();

    final prefs = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
    final user = await AuthService().currentUser();

    await Future.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;

    if (user != null) {
      goTo(context, dashboardFor(user));
    } else if (!seenOnboarding) {
      goTo(context, const OnboardingScreen());
    } else {
      goTo(context, const LoginScreen());
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const logoSize = 200.0;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: SizedBox(
                  width: logoSize,
                  height: logoSize,
                  child: Stack(
                    children: [
                      // light square behind the QR (only visible in dark mode)
                      Positioned.fill(
                        child: Center(
                          child: Container(
                            width: logoSize * 0.66,
                            height: logoSize * 0.66,
                            decoration: BoxDecoration(
                              color: c.logoBackdrop,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      RotationTransition(turns: _spin, child: const Image(image: _outerRing)),
                      RotationTransition(turns: _innerTurns, child: const Image(image: _innerRing)),
                      const Image(image: _qr),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ShoutText('NDAHARI!', animation: _intro, color: c.text),
            const SizedBox(height: 10),
            FadeTransition(
              opacity: _taglineFade,
              child: Text(
                'Be there. Be counted.',
                style: TextStyle(fontSize: 16, color: c.textSoft, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Letters pop in one by one with a bounce.
class ShoutText extends StatelessWidget {
  final String text;
  final Animation<double> animation;
  final Color color;
  final double fontSize;

  const ShoutText(this.text, {super.key, required this.animation, required this.color, this.fontSize = 52});

  @override
  Widget build(BuildContext context) {
    final letters = text.split('');

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(letters.length, (i) {
            final start = 0.45 + i * 0.05;
            final end = min(start + 0.25, 1.0);
            final t = ((animation.value - start) / (end - start)).clamp(0.0, 1.0);
            final scale = Curves.elasticOut.transform(t);

            return Opacity(
              opacity: t == 0 ? 0 : 1,
              child: Transform.scale(
                scale: scale,
                child: Text(
                  letters[i],
                  style: GoogleFonts.luckiestGuy(fontSize: fontSize, letterSpacing: 1, color: color),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}