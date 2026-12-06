import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_theme.dart';
import '../core/navigation.dart';
import '../widgets/app_widgets.dart';
import 'auth/login_screen.dart';

class _Slide {
  final String animation;
  final String title;
  final String text;
  final bool loop;

  const _Slide({required this.animation, required this.title, required this.text, this.loop = true});
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      animation: 'assets/animations/student_walking.json',
      title: 'Attendance, made simple',
      text: 'Your lecturer starts the class and a QR code appears on the screen. No paper, no lists.',
    ),
    _Slide(
      animation: 'assets/animations/student_scanning.json',
      title: 'Scan to say "I\'m here!"',
      text: 'Scan the code with your phone. It changes every 30 seconds and only works on campus.',
    ),
    _Slide(
      animation: 'assets/animations/attendance_success.json',
      title: 'You\'re counted',
      text: 'Follow your attendance in every course and get a heads-up before you fall below 75%.',
      loop: false,
    ),
  ];

  bool get _isFirst => _page == 0;
  bool get _isLast => _page == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;
    goTo(context, const LoginScreen());
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _pageController.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    }
  }

  void _back() {
    _pageController.previousPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // ── header ──
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        const BrandHeader(),
                        const Spacer(),
                        AnimatedOpacity(
                          opacity: _isLast ? 0 : 1,
                          duration: const Duration(milliseconds: 250),
                          child: TextButton(
                            onPressed: _isLast ? null : _finish,
                            child: Text('Skip',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.textSoft)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── slides ──
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      allowImplicitScrolling: true,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) {
                        final slide = _slides[i];
                        final active = i == _page;
                        return Column(
                          children: [
                            Expanded(
                              child: Lottie.asset(
                                slide.animation,
                                key: ValueKey('${slide.animation}-$active'),
                                animate: active,
                                repeat: slide.loop,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                frameRate: FrameRate.max,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(slide.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text, height: 1.2)),
                            const SizedBox(height: 12),
                            Text(slide.text,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16, color: c.textSoft, height: 1.5)),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),
                  ),

                  // ── back + dots + next ──
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 28),
                    child: Row(
                      children: [
                        AnimatedOpacity(
                          opacity: _isFirst ? 0 : 1,
                          duration: const Duration(milliseconds: 250),
                          child: SizedBox(
                            width: 54,
                            height: 54,
                            child: OutlinedButton(
                              onPressed: _isFirst ? null : _back,
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: const CircleBorder(),
                                side: BorderSide(color: c.border, width: 1.5),
                                foregroundColor: c.text,
                              ),
                              child: const Icon(Icons.arrow_back_rounded, size: 22),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(_slides.length, (i) {
                                final active = i == _page;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  width: active ? 26 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: active ? c.primary : c.border,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: _isLast ? 170 : 124,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _next,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.primary,
                              foregroundColor: c.onPrimary,
                              elevation: 0,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(_isLast ? 'Get started' : 'Next',
                                      overflow: TextOverflow.fade, softWrap: false),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}