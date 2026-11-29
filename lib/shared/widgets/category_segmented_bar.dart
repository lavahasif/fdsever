import 'package:flutter/material.dart';
import '../../features/theme_studio/models/theme_studio_tokens.dart';

class CategoryTabItem {
  final String title;
  final IconData icon;
  final String? badgeText;
  final bool showActiveDot;

  const CategoryTabItem({
    required this.title,
    required this.icon,
    this.badgeText,
    this.showActiveDot = false,
  });
}

class CategorySegmentedBar extends StatelessWidget {
  final List<CategoryTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const CategorySegmentedBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeTokens;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: tokens.borderWidth,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(
              color: tokens.border,
              width: tokens.borderWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              final isSelected = selectedIndex == index;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  color: isSelected ? tokens.surface2 : Colors.transparent,
                  borderRadius: BorderRadius.circular((tokens.radius - 2).clamp(0, 18)),
                  elevation: isSelected ? 1 : 0,
                  shadowColor: Colors.black26,
                  child: InkWell(
                    onTap: () => onTabSelected(index),
                    borderRadius: BorderRadius.circular((tokens.radius - 2).clamp(0, 18)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            tab.icon,
                            size: 16,
                            color: isSelected ? tokens.accent : tokens.muted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tab.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? tokens.fg : tokens.muted,
                            ),
                          ),
                          if (tab.showActiveDot) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                          if (tab.badgeText != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: tokens.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: tokens.border),
                              ),
                              child: Text(
                                tab.badgeText!,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: tokens.fg,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
