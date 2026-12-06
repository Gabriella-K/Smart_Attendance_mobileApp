import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/class_session.dart';
import '../../models/course.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';
import 'course_report_screen.dart';

class LecturerHomeTab extends StatefulWidget {
  final AppUser user;
  final VoidCallback onStartClass;
  final ValueChanged<String> onOpenLive;
  final VoidCallback onSeeAllCourses;
  final VoidCallback onOpenProfile;

  const LecturerHomeTab({
    super.key,
    required this.user,
    required this.onStartClass,
    required this.onOpenLive,
    required this.onSeeAllCourses,
    required this.onOpenProfile,
  });

  @override
  State<LecturerHomeTab> createState() => _LecturerHomeTabState();
}

class _LecturerHomeTabState extends State<LecturerHomeTab> {
  final _service = AttendanceService();
  late final Stream<List<Course>> _courses = _service.watchLecturerCourses(widget.user.uid);
  late final Stream<List<ClassSession>> _open = _service.watchOpenSessions(widget.user.uid);

  Stream<int>? _countStream;
  String _countKey = '';

  /// Live number of check-ins, remade only when the session changes.
  Stream<int> _countFor(ClassSession session) {
    if (_countStream == null || session.id != _countKey) {
      _countKey = session.id;
      _countStream = _service.watchCheckInCount(session.id, widget.user.uid);
    }
    return _countStream!;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
            children: [
              HomeTopBar(user: widget.user, onAvatarTap: widget.onOpenProfile),
              const SizedBox(height: 24),

              // ── hero: ready / running ──
              StreamBuilder<List<ClassSession>>(
                stream: _open,
                builder: (context, snap) {
                  final open = snap.data ?? [];
                  if (open.isEmpty) {
                    return HeroCard(
                      name: widget.user.firstName,
                      title: 'Ready for class?',
                      line: 'Start a session and put the QR code on the projector.',
                      buttonLabel: 'Start class',
                      buttonIcon: Icons.play_arrow_rounded,
                      onPressed: widget.onStartClass,
                    );
                  }
                  final session = open.first;
                  return StreamBuilder<int>(
                    stream: _countFor(session),
                    builder: (context, countSnap) {
                      final count = countSnap.data ?? 0;
                      return HeroCard(
                        name: widget.user.firstName,
                        title: '${session.courseName} is running',
                        line: 'Started ${formatTime(session.startedAt)} · $count checked in',
                        buttonLabel: 'Open',
                        buttonIcon: Icons.qr_code_2_rounded,
                        onPressed: () => widget.onOpenLive(session.id),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),

              // ── numbers + short course list ──
              StreamBuilder<List<Course>>(
                stream: _courses,
                builder: (context, snap) {
                  final courses = snap.data ?? [];
                  final totalStudents = courses.fold<int>(0, (sum, c) => sum + c.studentIds.length);

                  return Column(
                    children: [
                      Row(
                        children: [
                          _StatTile(icon: Icons.menu_book_rounded, value: '${courses.length}', label: 'Courses'),
                          const SizedBox(width: 12),
                          _StatTile(icon: Icons.groups_rounded, value: '$totalStudents', label: 'Students'),
                        ],
                      ),
                      const SizedBox(height: 28),
                      SectionTitle(
                        title: 'My courses',
                        actionLabel: 'See all',
                        actionIcon: Icons.arrow_forward_rounded,
                        onAction: widget.onSeeAllCourses,
                      ),
                      const SizedBox(height: 12),
                      if (snap.connectionState == ConnectionState.waiting)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (courses.isEmpty)
                        const EmptyState(
                          icon: Icons.menu_book_rounded,
                          title: 'No courses yet',
                          text: 'Open the Courses tab and tap "New course".',
                        )
                      else
                        ...courses.take(3).map((course) => _CourseRow(
                          course: course,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => CourseReportScreen(course: course)),
                          ),
                        )),
                    ],
                  );
                },
              ),
              // keeps "c" used for future widgets
              SizedBox(height: 0, child: ColoredBox(color: c.background)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatTile({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: c.accent, size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.text)),
                Text(label, style: TextStyle(fontSize: 12, color: c.textSoft)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact course row on Home: tap to see attendance.
class _CourseRow extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;

  const _CourseRow({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(14)),
                  child: Icon(Icons.menu_book_rounded, color: c.accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.name,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                      const SizedBox(height: 3),
                      Text('${course.studentIds.length} students · code ${course.code}',
                          style: TextStyle(fontSize: 12, color: c.textSoft)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.hint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}