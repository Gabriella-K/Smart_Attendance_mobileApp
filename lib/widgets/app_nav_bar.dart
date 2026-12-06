import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// One tab: icon + label.
class NavItem {
  final IconData icon;
  final String label;
  const NavItem(this.icon, this.label);
}

/// Floating bottom bar: 2 tabs | big round button | 2 tabs.
class AppNavBar extends StatelessWidget {
  final List<NavItem> items; // exactly 4
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final IconData centerIcon;
  final String centerTooltip;
  final VoidCallback onCenterPressed;

  const AppNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTabSelected,
    required this.centerIcon,
    required this.centerTooltip,
    required this.onCenterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Center(
          heightFactor: 1, // only as tall as the bar
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: c.navBar,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: c.border),
                boxShadow: [BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, 8))],
              ),
              child: Row(
                children: [
                  _tab(context, 0),
                  _tab(context, 1),
                  // the round main button
                  Expanded(
                    child: Center(
                      child: Tooltip(
                        message: centerTooltip,
                        child: Material(
                          color: c.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onCenterPressed,
                            child: SizedBox(
                              width: 56,
                              height: 56,
                              child: Icon(centerIcon, color: c.onPrimary, size: 26),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _tab(context, 2),
                  _tab(context, 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final c = context.colors;
    final selected = index == currentIndex;
    final color = selected ? c.accent : c.hint;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onTabSelected(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // the selected tab gets a soft pill behind its icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? c.tile : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(items[index].icon, color: color, size: 22),
            ),
            const SizedBox(height: 3),
            Text(
              items[index].label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}