import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../widgets/app_nav_bar.dart';
import '../common/profile_tab.dart';
import 'scan_screen.dart';
import 'student_courses_tab.dart';
import 'student_history_tab.dart';
import 'student_home_tab.dart';

/// The student app: 4 tabs + the Scan button in the middle of the bar.
class StudentShell extends StatefulWidget {
  final AppUser user;
  const StudentShell({super.key, required this.user});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _tab = 0; // 0 Home, 1 Courses, 2 History, 3 Profile

  void _openScanner() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ScanScreen(student: widget.user)),
    );
  }

  void _goToTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final tabs = [
      StudentHomeTab(
        user: widget.user,
        onScan: _openScanner,
        onSeeAllCourses: () => _goToTab(1),
        onOpenProfile: () => _goToTab(3),
      ),
      StudentCoursesTab(user: widget.user),
      StudentHistoryTab(user: widget.user),
      ProfileTab(user: widget.user),
    ];

    return Scaffold(
      extendBody: true, // content scrolls behind the floating bar
      body: IndexedStack(index: _tab, children: tabs), // keeps each tab alive
      bottomNavigationBar: AppNavBar(
        items: const [
          NavItem(Icons.home_rounded, 'Home'),
          NavItem(Icons.menu_book_rounded, 'Courses'),
          NavItem(Icons.history_rounded, 'History'),
          NavItem(Icons.person_rounded, 'Profile'),
        ],
        currentIndex: _tab,
        onTabSelected: _goToTab,
        centerIcon: Icons.qr_code_scanner_rounded,
        centerTooltip: 'Scan',
        onCenterPressed: _openScanner,
      ),
    );
  }
}