import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../widgets/dashboard_widgets.dart';

/// Placeholder tab (History arrives in part 2).
class ComingSoonTab extends StatelessWidget {
  final String title;
  final IconData icon;
  final String text;

  const ComingSoonTab({super.key, required this.title, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
            children: [
              Text(title, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
              const SizedBox(height: 20),
              EmptyState(icon: icon, title: 'Coming soon', text: text),
            ],
          ),
        ),
      ),
    );
  }
}