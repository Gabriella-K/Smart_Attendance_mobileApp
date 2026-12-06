import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/check_in.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';

/// Every class I checked in to: course, date, time, Present / Late.
class StudentHistoryTab extends StatefulWidget {
  final AppUser user;
  const StudentHistoryTab({super.key, required this.user});

  @override
  State<StudentHistoryTab> createState() => _StudentHistoryTabState();
}

class _StudentHistoryTabState extends State<StudentHistoryTab> {
  late final Stream<List<CheckIn>> _history = AttendanceService().watchMyHistory(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<CheckIn>>(
            stream: _history,
            builder: (context, snap) {
              final list = snap.data ?? [];
              final late = list.where((x) => x.isLate).length;

              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                children: [
                  Text('History', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
                  const SizedBox(height: 4),
                  Text('${list.length} check-ins · $late late', style: TextStyle(color: c.textSoft)),
                  const SizedBox(height: 20),
                  if (snap.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (list.isEmpty)
                    const EmptyState(
                      icon: Icons.history_rounded,
                      title: 'No check-ins yet',
                      text: 'When you scan a QR code in class, it will be listed here.',
                    )
                  else
                    ...list.map((checkIn) => _HistoryRow(checkIn: checkIn)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final CheckIn checkIn;
  const _HistoryRow({required this.checkIn});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final late = checkIn.isLate;
    final color = late ? c.warning : c.success;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color.withAlpha(35), borderRadius: BorderRadius.circular(14)),
            child: Icon(late ? Icons.schedule_rounded : Icons.check_rounded, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(checkIn.courseName,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 3),
                Text('${formatDate(checkIn.checkedInAt)} · ${formatTime(checkIn.checkedInAt)}',
                    style: TextStyle(fontSize: 12, color: c.textSoft)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withAlpha(35), borderRadius: BorderRadius.circular(20)),
            child: Text(late ? 'Late' : 'Present',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
          ),
        ],
      ),
    );
  }
}