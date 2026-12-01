import 'package:flutter/material.dart';
import '../providers/theme_provider.dart';
import '../translations.dart';

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  final VoidCallback onSearchTapped;
  final bool isBangla;
  final bool isDark;

  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onSearchTapped,
    required this.isBangla,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette(isDark);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Row(
            children: [
              // Home Tab (exact 1/3 width)
              Expanded(
                child: _NavBarItem(
                  icon: Icons.home_rounded,
                  label: AppTexts.get('navHome', isBangla),
                  isSelected: selectedIndex == 0,
                  palette: palette,
                  onTap: () => onTabSelected(0),
                ),
              ),

              // Search Action (exact center 1/3 width — sits at 50% of screen)
              Expanded(
                child: _NavBarItem(
                  icon: Icons.search_rounded,
                  label: AppTexts.get('navSearch', isBangla),
                  isSelected: false,
                  palette: palette,
                  onTap: onSearchTapped,
                ),
              ),

              // Bookmarks Tab (exact 1/3 width)
              Expanded(
                child: _NavBarItem(
                  icon: Icons.bookmark_rounded,
                  label: AppTexts.get('navBookmarks', isBangla),
                  isSelected: selectedIndex == 1,
                  palette: palette,
                  onTap: () => onTabSelected(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final AppPalette palette;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? palette.accent : palette.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
