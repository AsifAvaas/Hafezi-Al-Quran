import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WakelockNotifier extends Notifier<bool> {
  static const _storageKey = 'keepScreenAwake';

  @override
  bool build() {
    _load();
    // Enabled by default so the screen doesn't turn off mid-recitation.
    return true;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_storageKey) ?? true;
  }

  Future<void> setKeepAwake(bool enabled) async {
    if (state == enabled) return;
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_storageKey, enabled);
  }

  Future<void> toggle() => setKeepAwake(!state);
}

final wakelockProvider = NotifierProvider<WakelockNotifier, bool>(() {
  return WakelockNotifier();
});
