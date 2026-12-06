import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/navigation.dart';
import '../../core/theme_controller.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class ProfileTab extends StatelessWidget {
  final AppUser user;
  const ProfileTab({super.key, required this.user});

  Future<void> _logOut(BuildContext context) async {
    await AuthService().logOut();
    if (!context.mounted) return;
    goTo(context, const LoginScreen());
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
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 120), // room for the bottom bar
            children: [
              Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
              const SizedBox(height: 20),

              // ── who you are ──
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(color: c.shadow, blurRadius: 20, offset: const Offset(0, 6))],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: c.primary,
                      child: Text(
                        user.initial,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.onPrimary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.fullName,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c.text)),
                          const SizedBox(height: 2),
                          Text(user.email, style: TextStyle(fontSize: 13, color: c.textSoft)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(20)),
                            child: Text(
                              user.isLecturer ? 'Lecturer' : 'Student · ID ${user.studentId ?? ''}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── light / dark ──
              Text('Appearance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.text)),
              const SizedBox(height: 12),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeController,
                builder: (context, mode, child) => _ThemeChoice(current: mode),
              ),
              const SizedBox(height: 32),

              // ── log out ──
              SizedBox(
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: () => _logOut(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Log out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.danger,
                    side: BorderSide(color: c.danger.withAlpha(90)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// System | Light | Dark – the selected one is filled.
class _ThemeChoice extends StatelessWidget {
  final ThemeMode current;
  const _ThemeChoice({required this.current});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          _option(context, ThemeMode.system, Icons.brightness_auto_rounded, 'System'),
          _option(context, ThemeMode.light, Icons.light_mode_rounded, 'Light'),
          _option(context, ThemeMode.dark, Icons.dark_mode_rounded, 'Dark'),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, ThemeMode mode, IconData icon, String label) {
    final c = context.colors;
    final selected = current == mode;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => themeController.setMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? c.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: selected ? c.onPrimary : c.textSoft),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? c.onPrimary : c.textSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}