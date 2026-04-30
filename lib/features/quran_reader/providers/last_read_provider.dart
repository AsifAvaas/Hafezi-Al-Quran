import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LastRead {
  final int page;
  final String surahName;

  LastRead({required this.page, required this.surahName});
}

// 1. Changed StateNotifier to Notifier
class LastReadNotifier extends Notifier<LastRead?> {
  // 2. Modern Riverpod uses a build() method to set the initial state
  @override
  LastRead? build() {
    _loadLastRead(); // Load the saved data in the background
    return null; // Initial state is null while loading
  }

  Future<void> _loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    final page = prefs.getInt('last_read_page');
    final surah = prefs.getString('last_read_surah');

    if (page != null && surah != null) {
      state = LastRead(page: page, surahName: surah);
    }
  }

  Future<void> saveLastRead(int page, String surah) async {
    state = LastRead(page: page, surahName: surah);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_read_page', page);
    await prefs.setString('last_read_surah', surah);
  }
}

// 3. Changed StateNotifierProvider to NotifierProvider
final lastReadProvider = NotifierProvider<LastReadNotifier, LastRead?>(() {
  return LastReadNotifier();
});
