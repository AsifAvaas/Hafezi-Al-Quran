import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends Notifier<bool> {
  @override
  bool build() {
    _loadTheme();
    return false;
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('isDarkMode') ?? false;
  }

  Future<void> toggleTheme() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', state);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, bool>(() {
  return ThemeNotifier();
});

class AppPalette {
  final bool isDark;

  const AppPalette(this.isDark);

  Color get background =>
      isDark ? const Color(0xFF121614) : const Color(0xFFFAF8F5);
  Color get surface =>
      isDark ? const Color(0xFF1B211E) : const Color(0xFFFAF8F5);
  Color get headerBg =>
      isDark ? const Color(0xFF1B211E) : const Color(0xFFEBE4D8);
  Color get inputFill => isDark ? const Color(0xFF262E2A) : Colors.white;
  Color get badgeBg => isDark ? const Color(0xFF262E2A) : Colors.black12;
  Color get border =>
      isDark ? const Color(0xFF2C3530) : const Color(0xFFE5D9C8);
  Color get divider => isDark ? Colors.white12 : Colors.black12;
  Color get accent =>
      isDark ? const Color(0xFF4CAF73) : const Color(0xFF165D31);
  Color get heroCardBg =>
      isDark ? const Color(0xFF184A2C) : const Color(0xFF165D31);
  Color get topBarGlass =>
      isDark ? const Color(0xEE181E1B) : const Color(0xEEFAF8F5);
  Color get textPrimary => isDark ? const Color(0xFFF2EFE9) : Colors.black87;
  Color get textSecondary => isDark ? Colors.white70 : Colors.black54;
  Color get textMuted => isDark ? Colors.white38 : Colors.black38;

  /// Maps white Mushaf paper (255,255,255) -> deep dark (18,22,20) matching
  /// [background], and black ink (0,0,0) -> warm parchment cream (237,230,214).
  static const ColorFilter mushafDarkFilter = ColorFilter.matrix(<double>[
    -0.85882, 0, 0, 0, 237,
    0, -0.81569, 0, 0, 230,
    0, 0, -0.76078, 0, 214,
    0, 0, 0, 1, 0,
  ]);
}
