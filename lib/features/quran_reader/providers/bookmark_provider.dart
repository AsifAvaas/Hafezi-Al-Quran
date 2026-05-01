import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The data structure holding the 4 pieces of info you requested
class Bookmark {
  final String id; // A unique ID (we will use a timestamp)
  final String name;
  final String surahName;
  final int page;
  final String date;

  Bookmark({
    required this.id,
    required this.name,
    required this.surahName,
    required this.page,
    required this.date,
  });

  // Convert to a Map to save to local storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'surahName': surahName,
      'page': page,
      'date': date,
    };
  }

  // Convert from a Map when loading the app
  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'],
      name: map['name'],
      surahName: map['surahName'],
      page: map['page'],
      date: map['date'],
    );
  }
}

// The modern Riverpod Notifier
class BookmarkNotifier extends Notifier<List<Bookmark>> {
  static const _storageKey = 'quran_bookmarks';

  @override
  List<Bookmark> build() {
    _loadBookmarks();
    return []; // Start with an empty list while loading
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? bookmarksJson = prefs.getString(_storageKey);

    if (bookmarksJson != null) {
      final List<dynamic> decodedList = json.decode(bookmarksJson);
      state = decodedList.map((map) => Bookmark.fromMap(map)).toList();
    }
  }

  Future<void> addBookmark(Bookmark bookmark) async {
    // Add the new bookmark to the existing list
    final newState = [...state, bookmark];
    state = newState; // Update the UI

    // Save the new list to device storage
    final prefs = await SharedPreferences.getInstance();
    final encodedList = json.encode(newState.map((b) => b.toMap()).toList());
    await prefs.setString(_storageKey, encodedList);
  }

  // ADD THESE TWO METHODS TO YOUR BOOKMARK NOTIFIER:
  Future<void> updateBookmark(Bookmark updatedBookmark) async {
    // Replace the old bookmark with the new one
    final newState = state
        .map((b) => b.id == updatedBookmark.id ? updatedBookmark : b)
        .toList();
    state = newState;

    // Save to storage
    final prefs = await SharedPreferences.getInstance();
    final encodedList = json.encode(newState.map((b) => b.toMap()).toList());
    await prefs.setString('quran_bookmarks', encodedList); // _storageKey
  }

  Future<void> deleteBookmark(String id) async {
    // Filter out the deleted bookmark
    final newState = state.where((b) => b.id != id).toList();
    state = newState;

    // Save to storage
    final prefs = await SharedPreferences.getInstance();
    final encodedList = json.encode(newState.map((b) => b.toMap()).toList());
    await prefs.setString('quran_bookmarks', encodedList); // _storageKey
  }
}

// The provider we will watch in the UI
final bookmarkProvider = NotifierProvider<BookmarkNotifier, List<Bookmark>>(() {
  return BookmarkNotifier();
});
