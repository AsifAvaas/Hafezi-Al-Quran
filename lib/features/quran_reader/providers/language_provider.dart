import 'package:flutter_riverpod/flutter_riverpod.dart';

// false = English, true = Bangla
class LanguageNotifier extends Notifier<bool> {
  @override
  bool build() {
    return false; // Default language is English
  }

  void toggleLanguage() {
    state = !state;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, bool>(() {
  return LanguageNotifier();
});
