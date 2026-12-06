import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../models/check_in.dart';
import '../../models/class_session.dart';
import '../../services/attendance_service.dart';

/// What the lecturer puts on the projector:
/// the QR (changes every 30 s) + the list of students growing live.
/// Also used from History to look at a closed session.
class LiveSessionScreen extends StatefulWidget {
  final String sessionId;
  final AppUser lecturer;

  const LiveSessionScreen({super.key, required this.sessionId, required this.lecturer});

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> {
  final _service = AttendanceService();
  late final Stream<ClassSession> _session = _service.watchSession(widget.sessionId);
  late final Stream<List<CheckIn>> _checkIns = _service.watchCheckIns(widget.sessionId, widget.lecturer.uid);

  Timer? _timer;
  String? _code; // the secret part inside the QR
  int _secondsLeft = AppConstants.qrSeconds;
  bool _rotating = false;
  bool _started = false;

  @override
  void dispose() {
    _timer?.cancel(); // always stop timers when the page closes
    super.dispose();
  }

  void _startRotation() {
    _rotate(); // first code
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_code == null) return;
    if (_secondsLeft <= 1) {
      _rotate();
    } else {
      setState(() => _secondsLeft--);
    }
  }

  /// Save the new code FIRST, then show it.
  /// (Otherwise a fast student could scan a code the server doesn't know yet.)
  Future<void> _rotate() async {
    if (_rotating) return;
    _rotating = true;
    try {
      final code = await _service.showNewCode(widget.sessionId, _code);
      if (!mounted) return;
      setState(() {
        _code = code;
        _secondsLeft = AppConstants.qrSeconds;
      });
    } catch (e) {
      if (mounted) showMessage(context, 'Could not refresh the code: $e');
    } finally {
      _rotating = false;
    }
  }

  Future<void> _close() async {
    final c = context.colors;
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.card,
        title: Text('Close this session?', style: TextStyle(color: c.text, fontWeight: FontWeight.w800)),
        content: Text('Students will no longer be able to check in.', style: TextStyle(color: c.textSoft)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Close session', style: TextStyle(color: c.danger, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (yes != true) return;
    _timer?.cancel();
    await _service.closeSession(widget.sessionId);
  }

  void _export(ClassSession session, List<CheckIn> list) {
    Clipboard.setData(ClipboardData(text: exportSessionText(session, list)));
    showMessage(context, 'List copied. Paste it into an email or a document.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return StreamBuilder<ClassSession>(
      stream: _session,
      builder: (context, sessionSnap) {
        if (!sessionSnap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final session = sessionSnap.data!;

        // Start the 30-second codes once, only if the session is open.
        // (After the frame, because we must not call setState while building.)
        if (session.isOpen && !_started) {
          _started = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _startRotation();
          });
        }
        if (!session.isOpen) _timer?.cancel();

        return StreamBuilder<List<CheckIn>>(
          stream: _checkIns,
          builder: (context, checkSnap) {
            final list = checkSnap.data ?? [];

            return Scaffold(
              appBar: AppBar(
                backgroundColor: c.background,
                surfaceTintColor: Colors.transparent,
                foregroundColor: c.text,
                title: Text(session.courseName, style: TextStyle(fontWeight: FontWeight.w800, color: c.text)),
                actions: [
                  IconButton(
                    tooltip: 'Export list as text',
                    icon: const Icon(Icons.ios_share_rounded),
                    onPressed: () => _export(session, list),
                  ),
                  if (session.isOpen)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton(
                        onPressed: _close,
                        child: Text('Close session',
                            style: TextStyle(color: c.danger, fontWeight: FontWeight.w800)),
                      ),
                    ),
                ],
              ),
              body: LayoutBuilder(
                builder: (context, box) {
                  final wide = box.maxWidth > 800; // laptop / projector
                  final qrPanel = _QrPanel(
                    session: session,
                    code: _code,
                    secondsLeft: _secondsLeft,
                    count: list.length,
                    qrSize: wide ? 380 : 250,
                  );
                  final listPanel = _CheckInList(list: list);

                  if (wide) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: qrPanel),
                          const SizedBox(width: 24),
                          Expanded(flex: 2, child: SingleChildScrollView(child: listPanel)),
                        ],
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [qrPanel, const SizedBox(height: 24), listPanel],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

/// The white QR card. White in BOTH modes: a QR must be dark on light to scan well.
class _QrPanel extends StatelessWidget {
  final ClassSession session;
  final String? code;
  final int secondsLeft;
  final int count;
  final double qrSize;

  const _QrPanel({
    required this.session,
    required this.code,
    required this.secondsLeft,
    required this.count,
    required this.qrSize,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (!session.isOpen) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline_rounded, size: 56, color: AppColors.navy),
          const SizedBox(height: 12),
          const Text('Session closed',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.deepNavy)),
          const SizedBox(height: 6),
          Text('$count student${count == 1 ? '' : 's'} checked in · ${formatDate(session.startedAt)}',
              style: const TextStyle(color: AppColors.teal)),
        ],
      );
    } else if (code == null) {
      content = const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator());
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Scan to check in',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.deepNavy)),
          const SizedBox(height: 6),
          Text(
            'Started ${formatTime(session.startedAt)} · late after ${formatTime(session.lateAt)}',
            style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          QrImageView(
            data: 'NDAHARI|${session.id}|$code', // what the student's phone reads
            size: qrSize,
            backgroundColor: Colors.white,
            eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.deepNavy),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: AppColors.deepNavy,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: qrSize,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: secondsLeft / AppConstants.qrSeconds,
                minHeight: 8,
                color: AppColors.navy,
                backgroundColor: const Color(0xFFE6EEF5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('New code in $secondsLeft s', style: const TextStyle(color: AppColors.teal)),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: Center(child: content),
    );
  }
}

/// "Checked in · 12" + a row per student. New rows fade and slide in.
class _CheckInList extends StatelessWidget {
  final List<CheckIn> list;
  const _CheckInList({required this.list});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lateCount = list.where((x) => x.isLate).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Checked in', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.text)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(20)),
              child: Text('${list.length}',
                  style: TextStyle(color: c.onPrimary, fontWeight: FontWeight.w800)),
            ),
            const Spacer(),
            if (lateCount > 0)
              Text('$lateCount late', style: TextStyle(color: c.warning, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 14),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text('Waiting for the first student…', style: TextStyle(color: c.textSoft)),
          ),
        for (final checkIn in list)
          TweenAnimationBuilder<double>(
            key: ValueKey(checkIn.id), // same key = not animated again on the next update
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOut,
            builder: (context, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, 14 * (1 - v)), child: child),
            ),
            child: _CheckInRow(checkIn: checkIn),
          ),
      ],
    );
  }
}

class _CheckInRow extends StatelessWidget {
  final CheckIn checkIn;
  const _CheckInRow({required this.checkIn});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final late = checkIn.isLate;
    final statusColor = late ? c.warning : c.success;
    final name = checkIn.studentName;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: c.tile,
            child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                style: TextStyle(color: c.accent, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
                if (checkIn.studentNumber.isNotEmpty)
                  Text('ID ${checkIn.studentNumber}', style: TextStyle(fontSize: 12, color: c.textSoft)),
              ],
            ),
          ),
          Text(formatTime(checkIn.checkedInAt), style: TextStyle(color: c.textSoft)),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withAlpha(35), borderRadius: BorderRadius.circular(20)),
            child: Text(late ? 'Late' : 'Present',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: statusColor)),
          ),
        ],
      ),
    );
  }
}