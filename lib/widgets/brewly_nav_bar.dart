import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class BrewlyNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const BrewlyNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Navigasi mengambang bergaya coffee bar: espresso pekat, aksen terracotta.
class BrewlyNavBar extends StatelessWidget {
  final List<BrewlyNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const BrewlyNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.darkCoffee,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkCoffee.withValues(alpha: 0.24),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final aktif = index == selectedIndex;

            return Expanded(
              child: Semantics(
                selected: aktif,
                button: true,
                label: item.label,
                child: InkWell(
                  onTap: () => onSelected(index),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: aktif ? AppColors.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          aktif ? item.activeIcon : item.icon,
                          size: 20,
                          color: aktif
                              ? AppColors.darkCoffee
                              : AppColors.cream.withValues(alpha: 0.62),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 8.5,
                            height: 1,
                            letterSpacing: 0.2,
                            fontWeight:
                                aktif ? FontWeight.w800 : FontWeight.w600,
                            color: aktif
                                ? AppColors.darkCoffee
                                : AppColors.cream.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
