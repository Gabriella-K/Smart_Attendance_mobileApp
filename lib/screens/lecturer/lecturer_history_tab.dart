import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/class_session.dart';
import '../../services/attendance_service.dart';
import '../../widgets/dashboard_widgets.dart';

/// All my past (and running) sessions. Tap one -> its list + Export.
class LecturerHistoryTab extends StatefulWidget {
  final AppUser user;
  final ValueChanged<String> onOpenSession;

  const LecturerHistoryTab({super.key, required this.user, required this.onOpenSession});

  @override
  State<LecturerHistoryTab> createState() => _LecturerHistoryTabState();
}

class _LecturerHistoryTabState extends State<LecturerHistoryTab> {
  late final Stream<List<ClassSession>> _sessions = AttendanceService().watchAllSessions(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<ClassSession>>(
            stream: _sessions,
            builder: (context, snap) {
              final list = snap.data ?? [];
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                children: [
                  Text('History', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
                  const SizedBox(height: 4),
                  Text('${list.length} sessions · tap one to see and export its list',
                      style: TextStyle(color: c.textSoft)),
                  const SizedBox(height: 20),
                  if (snap.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (list.isEmpty)
                    const EmptyState(
                      icon: Icons.history_rounded,
                      title: 'No sessions yet',
                      text: 'Press the ▶ button to start your first class.',
                    )
                  else
                    ...list.map((session) => _SessionRow(
                      session: session,
                      onTap: () => widget.onOpenSession(session.id),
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

class _SessionRow extends StatelessWidget {
  final ClassSession session;
  final VoidCallback onTap;

  const _SessionRow({required this.session, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final open = session.isOpen;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(14)),
                  child: Icon(open ? Icons.qr_code_2_rounded : Icons.event_available_rounded, color: c.accent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(session.courseName,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                      const SizedBox(height: 3),
                      Text('${formatDate(session.startedAt)} · ${formatTime(session.startedAt)}',
                          style: TextStyle(fontSize: 12, color: c.textSoft)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (open ? c.success : c.hint).withAlpha(35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    open ? 'Running' : 'Closed',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: open ? c.success : c.textSoft),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}