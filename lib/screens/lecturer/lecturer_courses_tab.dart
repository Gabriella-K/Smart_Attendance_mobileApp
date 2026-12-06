import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/course.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';
import 'course_report_screen.dart';

/// All my courses: join code, students, Attendance + Start session.
class LecturerCoursesTab extends StatefulWidget {
  final AppUser user;
  final Future<void> Function(Course course) onStartSession;

  const LecturerCoursesTab({super.key, required this.user, required this.onStartSession});

  @override
  State<LecturerCoursesTab> createState() => _LecturerCoursesTabState();
}

class _LecturerCoursesTabState extends State<LecturerCoursesTab> {
  final _service = AttendanceService();
  late final Stream<List<Course>> _courses = _service.watchLecturerCourses(widget.user.uid);

  Future<void> _newCourse() async {
    final name = await showInputSheet(
      context,
      title: 'New course',
      hint: 'Course name, e.g. Mobile Programming',
      buttonLabel: 'Create course',
      icon: Icons.menu_book_rounded,
    );
    if (name == null || name.isEmpty) return;
    await _service.createCourse(name, widget.user);
    if (!mounted) return;
    showMessage(context, 'Course created. Share its join code with your students.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<Course>>(
            stream: _courses,
            builder: (context, snap) {
              final courses = snap.data ?? [];
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                children: [
                  Row(
                    children: [
                      Text('Courses', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _newCourse,
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('New course'),
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (snap.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (courses.isEmpty)
                    const EmptyState(
                      icon: Icons.menu_book_rounded,
                      title: 'No courses yet',
                      text: 'Tap "New course" to create one. Students join it with its code.',
                    )
                  else
                    ...courses.map((course) => _CourseCard(
                      course: course,
                      onStart: () => widget.onStartSession(course),
                      onReport: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => CourseReportScreen(course: course)),
                      ),
                    )),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onStart;
  final VoidCallback onReport;

  const _CourseCard({required this.course, required this.onStart, required this.onReport});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final count = course.studentIds.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.menu_book_rounded, color: c.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
                    const SizedBox(height: 3),
                    Text('$count student${count == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 13, color: c.textSoft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // join code + copy
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Text('Join code', style: TextStyle(fontSize: 12, color: c.textSoft)),
                const SizedBox(width: 10),
                Text(
                  course.code,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.text, letterSpacing: 2),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Copy join code',
                  icon: Icon(Icons.copy_rounded, size: 18, color: c.textSoft),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: course.code));
                    showMessage(context, 'Join code ${course.code} copied');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReport,
                  icon: const Icon(Icons.bar_chart_rounded, size: 20),
                  label: const Text('Attendance'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.text,
                    side: BorderSide(color: c.border, width: 1.5),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: const Text('Start'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    elevation: 0,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}