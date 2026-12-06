import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../screens/lecturer/lecturer_shell.dart';
import '../screens/student/student_shell.dart';

/// Which app does this user see? (tabs + bottom bar)
Widget dashboardFor(AppUser user) {
  return user.isLecturer ? LecturerShell(user: user) : StudentShell(user: user);
}

/// Go to a page with a fade and remove all pages behind it.
void goTo(BuildContext context, Widget page) {
  Navigator.of(context).pushAndRemoveUntil(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
        (route) => false,
  );
}