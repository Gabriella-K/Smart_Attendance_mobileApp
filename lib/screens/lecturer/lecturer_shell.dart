import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../models/course.dart';
import '../../services/attendance_service.dart';
import '../../widgets/app_nav_bar.dart';
import '../common/profile_tab.dart';
import 'lecturer_courses_tab.dart';
import 'lecturer_history_tab.dart';
import 'lecturer_home_tab.dart';
import 'live_session_screen.dart';

/// The lecturer app: 4 tabs + "Start class" in the middle of the bar.
class LecturerShell extends StatefulWidget {
  final AppUser user;
  const LecturerShell({super.key, required this.user});

  @override
  State<LecturerShell> createState() => _LecturerShellState();
}

class _LecturerShellState extends State<LecturerShell> {
  final _service = AttendanceService();
  int _tab = 0; // 0 Home, 1 Courses, 2 History, 3 Profile

  void _goToTab(int index) => setState(() => _tab = index);

  /// Start a session for [course] and open the live QR page.
  Future<void> _startSession(Course course) async {
    final sessionId = await _service.startSession(course);
    if (!mounted) return;
    openLive(sessionId);
  }

  /// Opens the live page (running session) or the list of a closed one.
  void openLive(String sessionId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LiveSessionScreen(sessionId: sessionId, lecturer: widget.user)),
    );
  }

  /// Middle button: choose which course you are teaching now.
  Future<void> _pickCourseAndStart() async {
    final c = context.colors;
    final course = await showModalBottomSheet<Course>(
      context: context,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: StreamBuilder<List<Course>>(
            stream: _service.watchLecturerCourses(widget.user.uid),
            builder: (context, snap) {
              final courses = snap.data ?? [];
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Start a class',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.text)),
                  const SizedBox(height: 4),
                  Text('Which course are you teaching now?', style: TextStyle(color: c.textSoft)),
                  const SizedBox(height: 16),
                  if (!snap.hasData)
                    const Center(child: CircularProgressIndicator())
                  else if (courses.isEmpty)
                    Text('Create a course first in the Courses tab.', style: TextStyle(color: c.textSoft))
                  else
                    ...courses.map((course) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        onTap: () => Navigator.pop(sheetContext, course),
                        tileColor: c.tile,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        leading: Icon(Icons.menu_book_rounded, color: c.accent),
                        title: Text(course.name,
                            style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
                        subtitle: Text('${course.studentIds.length} students',
                            style: TextStyle(color: c.textSoft)),
                        trailing: Icon(Icons.play_arrow_rounded, color: c.accent),
                      ),
                    )),
                ],
              );
            },
          ),
        ),
      ),
    );
    if (course != null) await _startSession(course);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      LecturerHomeTab(
        user: widget.user,
        onStartClass: _pickCourseAndStart,
        onOpenLive: openLive,
        onSeeAllCourses: () => _goToTab(1),
        onOpenProfile: () => _goToTab(3),
      ),
      LecturerCoursesTab(user: widget.user, onStartSession: _startSession),
      LecturerHistoryTab(user: widget.user, onOpenSession: openLive),
      ProfileTab(user: widget.user),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tab, children: tabs),
      bottomNavigationBar: AppNavBar(
        items: const [
          NavItem(Icons.home_rounded, 'Home'),
          NavItem(Icons.menu_book_rounded, 'Courses'),
          NavItem(Icons.history_rounded, 'History'),
          NavItem(Icons.person_rounded, 'Profile'),
        ],
        currentIndex: _tab,
        onTabSelected: _goToTab,
        centerIcon: Icons.play_arrow_rounded,
        centerTooltip: 'Start class',
        onCenterPressed: _pickCourseAndStart,
      ),
    );
  }
}