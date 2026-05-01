import 'package:flutter/material.dart';
import '../translations.dart';

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  final VoidCallback onSearchTapped;
  final VoidCallback onLanguageTapped;
  final bool isBangla;

  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onSearchTapped,
    required this.onLanguageTapped,
    required this.isBangla,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFAF8F5),
        border: Border(top: BorderSide(color: Color(0xFFE5D9C8), width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Home Tab
              _NavBarItem(
                icon: Icons.home_rounded,
                label: AppTexts.get('navHome', isBangla),
                isSelected: selectedIndex == 0,
                onTap: () => onTabSelected(0),
              ),

              // Search Action (Does not change tab)
              _NavBarItem(
                icon: Icons.search_rounded,
                label: AppTexts.get('navSearch', isBangla),
                isSelected: false,
                onTap: onSearchTapped,
              ),

              // Bookmarks Tab
              _NavBarItem(
                icon: Icons.bookmark_rounded,
                label: AppTexts.get('navBookmarks', isBangla),
                isSelected: selectedIndex == 1,
                onTap: () => onTabSelected(1),
              ),

              // Language Toggle Action (Does not change tab)
              _NavBarItem(
                icon: Icons.language_rounded,
                label: isBangla ? 'বাংলা' : 'EN',
                isSelected: false,
                onTap: onLanguageTapped,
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
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // final color = isSelected ? const Color(0xFF8B6914) : Colors.black45;
    final color = isSelected ? const Color(0xFF165d31) : Colors.black45;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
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
