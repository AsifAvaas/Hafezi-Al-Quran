import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. Use the modern 'Notifier' class instead of the old StateNotifier
class LanguageNotifier extends Notifier<bool> {
  @override
  bool build() {
    // 2. Load preferences in the background when the provider starts
    _loadLanguage();
    // Default to false (English) while it loads
    return false;
  }

  // Load from local storage
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    // Look for 'isBangla' key. Update the state if found.
    state = prefs.getBool('isBangla') ?? false;
  }

  // Toggle and save to local storage
  Future<void> toggleLanguage() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isBangla', state);
  }
}

// 3. Use NotifierProvider to match the Notifier class
final languageProvider = NotifierProvider<LanguageNotifier, bool>(() {
  return LanguageNotifier();
});
