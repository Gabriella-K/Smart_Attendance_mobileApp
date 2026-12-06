import 'package:flutter/material.dart';

import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/class_session.dart';
import '../../models/course.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';

class StudentHomeTab extends StatefulWidget {
  final AppUser user;
  final VoidCallback onScan;
  final VoidCallback onSeeAllCourses;
  final VoidCallback onOpenProfile;

  const StudentHomeTab({
    super.key,
    required this.user,
    required this.onScan,
    required this.onSeeAllCourses,
    required this.onOpenProfile,
  });

  @override
  State<StudentHomeTab> createState() => _StudentHomeTabState();
}

class _StudentHomeTabState extends State<StudentHomeTab> {
  final _service = AttendanceService();
  late final Stream<List<Course>> _courses = _service.watchStudentCourses(widget.user.uid);

  // These streams depend on data, so we keep them and only remake them when the data changes.
  Stream<List<ClassSession>>? _liveStream;
  String _liveKey = '';
  Stream<DateTime?>? _checkInStream;
  String _checkInKey = '';

  /// Open sessions in MY courses. Remade only if my list of courses changes.
  Stream<List<ClassSession>> _liveFor(List<Course> courses) {
    final ids = courses.map((c) => c.id).toList()..sort();
    final key = ids.join(',');
    if (_liveStream == null || key != _liveKey) {
      _liveKey = key;
      _liveStream = _service.watchOpenSessionsForCourses(ids);
    }
    return _liveStream!;
  }

  /// Did I check in to this session? Remade only if the session changes.
  Stream<DateTime?> _checkInFor(ClassSession session) {
    if (_checkInStream == null || session.id != _checkInKey) {
      _checkInKey = session.id;
      _checkInStream = _service.watchMyCheckIn(session.id, widget.user.uid);
    }
    return _checkInStream!;
  }

  Future<Map<String, CourseStats>> _loadStats(List<Course> courses) async {
    final result = <String, CourseStats>{};
    await Future.wait(courses.map((course) async {
      result[course.id] = await _service.studentStats(course.id, widget.user.uid);
    }));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<Course>>(
            stream: _courses,
            builder: (context, courseSnap) {
              final courses = courseSnap.data ?? [];

              return StreamBuilder<List<ClassSession>>(
                stream: _liveFor(courses),
                builder: (context, liveSnap) {
                  final live = liveSnap.data ?? [];
                  final ClassSession? session = live.isEmpty ? null : live.first;

                  return FutureBuilder<Map<String, CourseStats>>(
                    future: _loadStats(courses),
                    builder: (context, statsSnap) {
                      final stats = statsSnap.data ?? {};
                      final lowCourses = courses.where((c) {
                        final p = stats[c.id]?.percent;
                        return p != null && p < 75;
                      }).toList();

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 120), // room for the bar
                        children: [
                          HomeTopBar(user: widget.user, onAvatarTap: widget.onOpenProfile),
                          const SizedBox(height: 24),

                          // ── the hero card: 3 situations ──
                          if (session == null)
                            HeroCard(
                              name: widget.user.firstName,
                              title: 'No class right now',
                              line: 'Enjoy your break',
                              buttonLabel: 'Scan',
                              onPressed: widget.onScan,
                            )
                          else
                            StreamBuilder<DateTime?>(
                              stream: _checkInFor(session),
                              builder: (context, checkSnap) {
                                final checkedInAt = checkSnap.data;
                                if (checkedInAt != null) {
                                  return HeroCard(
                                    name: widget.user.firstName,
                                    title: 'You\'re in!',
                                    line: '${session.courseName} · checked in at ${formatTime(checkedInAt)}',
                                  );
                                }
                                return HeroCard(
                                  name: widget.user.firstName,
                                  title: 'Ready to check in?',
                                  line: '${session.courseName} · started ${formatTime(session.startedAt)}',
                                  buttonLabel: 'Scan now',
                                  onPressed: widget.onScan,
                                );
                              },
                            ),

                          if (lowCourses.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            WarningBanner(
                              'Your attendance is below 75% in '
                                  '${lowCourses.map((c) => c.name).join(', ')}. '
                                  'Attend the next classes to stay eligible for exams.',
                            ),
                          ],

                          const SizedBox(height: 28),
                          SectionTitle(
                            title: 'My courses',
                            actionLabel: 'See all',
                            actionIcon: Icons.arrow_forward_rounded,
                            onAction: widget.onSeeAllCourses,
                          ),
                          const SizedBox(height: 12),

                          if (courseSnap.connectionState == ConnectionState.waiting)
                            const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (courses.isEmpty)
                            const EmptyState(
                              icon: Icons.menu_book_rounded,
                              title: 'No courses yet',
                              text: 'Open the Courses tab and tap "Join" with the code from your lecturer.',
                            )
                          else
                            ...courses.take(3).map((c) => AttendanceCard(
                              title: c.name,
                              subtitle: c.lecturerName,
                              stats: stats[c.id],
                            )),
                        ],
                      );
                    },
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