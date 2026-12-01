import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LastRead {
  final int page;
  final String surahName;

  LastRead({required this.page, required this.surahName});

  Map<String, dynamic> toMap() => {'page': page, 'surahName': surahName};

  static LastRead? fromRaw(String? raw) {
    if (raw == null) return null;
    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      return LastRead(page: map['page'] as int, surahName: map['surahName'] as String);
    } catch (_) {
      // Corrupted or pre-rewrite value — treat as "nothing saved yet".
      return null;
    }
  }
}

class LastReadNotifier extends Notifier<LastRead?> {
  static const _storageKey = 'last_read_v2';

  // Every write goes through this chain so writes are strictly ordered:
  // a save can never finish on disk after a save that was requested later
  // than it. No generation counters, no dropped writes — just FIFO.
  Future<void> _writeQueue = Future.value();

  @override
  LastRead? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final loaded = LastRead.fromRaw(prefs.getString(_storageKey));
    if (loaded != null) {
      state = loaded;
    }
  }

  /// Updates the in-memory state immediately (so the Home screen reflects it
  /// right away) and queues the disk write. Safe to call as often as needed —
  /// it is not itself debounced; callers decide how often to call it.
  void updateCurrentPage(int page, String surahName) {
    final value = LastRead(page: page, surahName: surahName);
    state = value;

    _writeQueue = _writeQueue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, json.encode(value.toMap()));
    });
  }
}

final lastReadProvider = NotifierProvider<LastReadNotifier, LastRead?>(() {
  return LastReadNotifier();
});
