import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'reading_screen.dart';
import '../providers/bookmark_provider.dart';

class BookmarkScreen extends ConsumerWidget {
  const BookmarkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the real bookmark data from the provider.
    // We reverse the list so the newest bookmarks appear at the top!
    final bookmarks = ref.watch(bookmarkProvider).reversed.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Bookmarks',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      // Check if the list is empty to show a nice placeholder message
      body: bookmarks.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 64,
                    color: Colors.black26,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No bookmarks yet.',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap the bookmark icon while\nreading to save a page!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black45, height: 1.5),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: bookmarks.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: Colors.black12),
              itemBuilder: (context, index) {
                final bookmark = bookmarks[index];

                return ListTile(
                  leading: const Icon(Icons.bookmark, color: Color(0xFF8B6914)),
                  title: Text(
                    bookmark.name, // The custom name the user typed
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  // We combine the Surah name and the Date into the subtitle
                  subtitle: Text('${bookmark.surahName} • ${bookmark.date}'),
                  trailing: Text(
                    'Page ${bookmark.page}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  onTap: () {
                    // Navigate to the exact page when tapped
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ReadingScreen(initialPage: bookmark.page - 1),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
