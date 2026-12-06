import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../services/attendance_service.dart';
import '../../widgets/app_widgets.dart';

/// Camera page. When a QR is seen: stop the camera, run all checks, show the result.
class ScanScreen extends StatefulWidget {
  final AppUser student;
  const ScanScreen({super.key, required this.student});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _scanner = MobileScannerController();
  final _service = AttendanceService();
  bool _busy = false; // true while checking -> ignore new scans

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy || capture.barcodes.isEmpty) return;
    final text = capture.barcodes.first.rawValue;
    if (text == null) return;

    setState(() => _busy = true);
    await _scanner.stop();

    String? error;
    try {
      error = await _service.checkIn(text, widget.student);
    } catch (e) {
      error = 'Something went wrong. Check your internet and try again.';
    }
    if (!mounted) return;
    await _showResult(error);
  }

  Future<void> _showResult(String? error) async {
    final c = context.colors;
    final ok = error == null;

    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ok)
                Lottie.asset('assets/animations/attendance_success.json', height: 150, repeat: false)
              else
                Container(
                  width: 84,
                  height: 84,
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  decoration: BoxDecoration(color: c.danger.withAlpha(30), shape: BoxShape.circle),
                  child: Icon(Icons.close_rounded, size: 44, color: c.danger),
                ),
              const SizedBox(height: 8),
              Text(
                ok ? 'You\'re checked in!' : 'Check-in refused',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: c.text),
              ),
              const SizedBox(height: 8),
              Text(
                ok ? 'Your attendance has been recorded. Enjoy the class.' : error ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSoft, height: 1.5),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: ok ? 'Done' : 'Scan again',
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(); // back to Home ("You're in!")
    } else {
      setState(() => _busy = false);
      await _scanner.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.white,
        title: const Text('Scan to check in', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Stack(
        children: [
          // the camera
          MobileScanner(controller: _scanner, onDetect: _onDetect),

          // the frame in the middle
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.white, width: 3),
                borderRadius: BorderRadius.circular(32),
              ),
            ),
          ),

          if (_busy) const Center(child: CircularProgressIndicator(color: AppColors.white)),

          // the tip at the bottom
          Positioned(
            left: 24,
            right: 24,
            bottom: 40,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Icon(_busy ? Icons.hourglass_top_rounded : Icons.qr_code_scanner_rounded, color: c.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _busy
                          ? 'Checking you in…'
                          : 'Point your camera at the QR code on the projector.',
                      style: TextStyle(fontWeight: FontWeight.w600, color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}