import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/app_theme.dart';
import '../../core/navigation.dart';
import '../../models/app_user.dart';
import '../../widgets/app_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  final AppUser user;
  const WelcomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  Lottie.asset('assets/animations/attendance_success.json', height: 220, repeat: false),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome to Ndahari, ${user.firstName}!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user.isLecturer
                        ? 'Your lecturer account is ready. Create a course and start your first session.'
                        : 'Your account is ready. Join your courses and check in to class.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: c.textSoft, height: 1.5),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    label: 'Go to my dashboard',
                    onPressed: () => goTo(context, dashboardFor(user)),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}