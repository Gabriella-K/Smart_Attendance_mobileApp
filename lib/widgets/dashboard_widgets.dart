import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../models/app_user.dart';
import '../services/attendance_service.dart';
import 'app_widgets.dart';

/// Logo on the left, round avatar on the right (tap -> Profile tab).
class HomeTopBar extends StatelessWidget {
  final AppUser user;
  final VoidCallback onAvatarTap;

  const HomeTopBar({super.key, required this.user, required this.onAvatarTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        const BrandHeader(),
        const Spacer(),
        GestureDetector(
          onTap: onAvatarTap,
          child: CircleAvatar(
            radius: 22,
            backgroundColor: c.primary,
            child: Text(user.initial, style: TextStyle(color: c.onPrimary, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}

/// The big navy card with the waving student.
/// The parent decides the words; this widget only draws them.
class HeroCard extends StatelessWidget {
  final String name;          // "Gabriella"
  final String title;         // "Ready to check in?"
  final String line;          // "Mobile Programming · started 10:05"
  final String? buttonLabel;  // null = no button
  final IconData buttonIcon;
  final VoidCallback? onPressed;

  const HeroCard({
    super.key,
    required this.name,
    required this.title,
    required this.line,
    this.buttonLabel,
    this.buttonIcon = Icons.qr_code_scanner_rounded,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias, // cut the circle + student at the rounded corners
      constraints: const BoxConstraints(minHeight: 200),
      decoration: BoxDecoration(color: c.hero, borderRadius: BorderRadius.circular(28)),
      child: Stack(
        children: [
          // soft circle behind the student
          Positioned(
            right: -36,
            top: 18,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(color: c.heroCircle, shape: BoxShape.circle),
            ),
          ),
          // the waving student, standing on the bottom edge
          Positioned(
            right: 0,
            top: 8,
            bottom: 0,
            width: 150,
            child: Lottie.asset(
              'assets/animations/character_waving.json',
              options: LottieOptions(enableMergePaths: true), // needed for his hair
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
            ),
          ),
          // the words (right padding keeps them clear of the student)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 140, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello $name,',
                  style: const TextStyle(color: AppColors.sky, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.sky, fontSize: 12.5, height: 1.4),
                ),
                if (buttonLabel != null) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: onPressed,
                    icon: Icon(buttonIcon, size: 18),
                    label: Text(buttonLabel!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.navy,
                      elevation: 0,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "My courses .......... See all"
class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.actionIcon = Icons.add_rounded,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.text)),
        const Spacer(),
        if (actionLabel != null)
          TextButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon, size: 20),
            label: Text(actionLabel!),
            style: TextButton.styleFrom(
              foregroundColor: c.textSoft,
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

/// Course (or student) card with an icon tile and a round % ring. Red below 75%.
class AttendanceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final CourseStats? stats; // null while loading
  final IconData icon;

  const AttendanceCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.stats,
    this.icon = Icons.menu_book_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final percent = stats?.percent;
    final low = percent != null && percent < 75;
    final color = low ? c.danger : c.accent;

    String detail;
    if (stats == null) {
      detail = 'Loading…';
    } else if (stats!.total == 0) {
      detail = 'No classes yet';
    } else {
      detail = '${stats!.attended} of ${stats!.total} classes${low ? ' · below 75%' : ''}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: low ? c.danger.withAlpha(70) : Colors.transparent),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          // icon tile
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: low ? c.danger.withAlpha(30) : c.tile,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          // texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 3),
                Text(subtitle, style: TextStyle(fontSize: 12, color: c.textSoft)),
                const SizedBox(height: 2),
                Text(detail, style: TextStyle(fontSize: 12, color: low ? c.danger : c.hint)),
              ],
            ),
          ),
          // % ring
          SizedBox(
            width: 50,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: percent == null ? 0 : percent / 100,
                    strokeWidth: 5,
                    color: color,
                    backgroundColor: c.tile,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  percent == null ? '—' : '$percent%',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Red box: "Your attendance is below 75% in ..."
class WarningBanner extends StatelessWidget {
  final String text;
  const WarningBanner(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.danger.withAlpha(25),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.danger.withAlpha(70)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: c.danger),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: c.danger, height: 1.45))),
        ],
      ),
    );
  }
}

/// Shown when a list is empty.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const EmptyState({super.key, required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(22)),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: c.tile, shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: c.accent),
          ),
          const SizedBox(height: 14),
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.text)),
          const SizedBox(height: 6),
          Text(text, textAlign: TextAlign.center, style: TextStyle(color: c.textSoft, height: 1.5)),
        ],
      ),
    );
  }
}

/// Bottom sheet with one text field + button. Returns the text, or null if closed.
Future<String?> showInputSheet(
    BuildContext context, {
      required String title,
      required String hint,
      required String buttonLabel,
      required IconData icon,
      bool capitalizeAll = false,
    }) {
  final controller = TextEditingController();
  final c = context.colors;

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.viewInsetsOf(sheetContext).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(3)),
            ),
          ),
          const SizedBox(height: 20),
          Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.text)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: c.text),
            textCapitalization: capitalizeAll ? TextCapitalization.characters : TextCapitalization.sentences,
            decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
            onSubmitted: (_) => Navigator.pop(sheetContext, controller.text.trim()),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: buttonLabel,
            onPressed: () => Navigator.pop(sheetContext, controller.text.trim()),
          ),
        ],
      ),
    ),
  );
}