import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/course.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';

/// All my courses with %, and "Join" with a code.
class StudentCoursesTab extends StatefulWidget {
  final AppUser user;
  const StudentCoursesTab({super.key, required this.user});

  @override
  State<StudentCoursesTab> createState() => _StudentCoursesTabState();
}

class _StudentCoursesTabState extends State<StudentCoursesTab> {
  final _service = AttendanceService();
  late final Stream<List<Course>> _courses = _service.watchStudentCourses(widget.user.uid);

  Future<Map<String, CourseStats>> _loadStats(List<Course> courses) async {
    final result = <String, CourseStats>{};
    await Future.wait(courses.map((course) async {
      result[course.id] = await _service.studentStats(course.id, widget.user.uid);
    }));
    return result;
  }

  Future<void> _joinCourse() async {
    final code = await showInputSheet(
      context,
      title: 'Join a course',
      hint: 'Code from your lecturer, e.g. K7PX2M',
      buttonLabel: 'Join course',
      icon: Icons.key_rounded,
      capitalizeAll: true,
    );
    if (code == null || code.isEmpty) return;

    final error = await _service.joinCourse(code, widget.user);
    if (!mounted) return;
    showMessage(context, error ?? 'Course joined');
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
            builder: (context, courseSnap) {
              final courses = courseSnap.data ?? [];
              return FutureBuilder<Map<String, CourseStats>>(
                future: _loadStats(courses),
                builder: (context, statsSnap) {
                  final stats = statsSnap.data ?? {};
                  return RefreshIndicator(
                    onRefresh: () async => setState(() {}),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                      children: [
                        Row(
                          children: [
                            Text('Courses',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
                            const Spacer(),
                            FilledButton.icon(
                              onPressed: _joinCourse,
                              icon: const Icon(Icons.add_rounded, size: 20),
                              label: const Text('Join'),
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
                        if (courseSnap.connectionState == ConnectionState.waiting)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (courses.isEmpty)
                          const EmptyState(
                            icon: Icons.menu_book_rounded,
                            title: 'No courses yet',
                            text: 'Tap "Join" and enter the code your lecturer gives you.',
                          )
                        else
                          ...courses.map((course) => AttendanceCard(
                            title: course.name,
                            subtitle: course.lecturerName,
                            stats: stats[course.id],
                          )),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}