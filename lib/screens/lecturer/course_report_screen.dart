import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/course.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';

/// Attendance % of every student in one course (lowest first).
class CourseReportScreen extends StatelessWidget {
  final Course course;
  const CourseReportScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.text,
        title: Text(course.name, style: TextStyle(fontWeight: FontWeight.w800, color: c.text)),
      ),
      body: FutureBuilder<List<StudentReport>>(
        future: AttendanceService().courseReport(course),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Could not load: ${snap.error}', style: TextStyle(color: c.danger)));
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final students = snap.data!;
          final below = students.where((s) {
            final p = s.stats.percent;
            return p != null && p < 75;
          }).length;
          final sessions = students.isEmpty ? 0 : students.first.stats.total;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  Row(
                    children: [
                      _Number(value: '$sessions', label: 'Classes held'),
                      const SizedBox(width: 10),
                      _Number(value: '${students.length}', label: 'Students'),
                      const SizedBox(width: 10),
                      _Number(value: '$below', label: 'Below 75%', warn: below > 0),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const SectionTitle(title: 'Students'),
                  const SizedBox(height: 12),
                  if (students.isEmpty)
                    EmptyState(
                      icon: Icons.groups_rounded,
                      title: 'No students yet',
                      text: 'Share the join code ${course.code} with your class.',
                    )
                  else
                    ...students.map((s) => AttendanceCard(
                      title: s.name,
                      subtitle: s.studentId.isEmpty ? 'Student' : 'ID ${s.studentId}',
                      stats: s.stats,
                      icon: Icons.person_rounded,
                    )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Number extends StatelessWidget {
  final String value;
  final String label;
  final bool warn;

  const _Number({required this.value, required this.label, this.warn = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: warn ? c.danger : c.text)),
            Text(label, style: TextStyle(fontSize: 12, color: c.textSoft)),
          ],
        ),
      ),
    );
  }
}