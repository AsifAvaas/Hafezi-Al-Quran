import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'reading_screen.dart';
import '../providers/bookmark_provider.dart';
import '../providers/language_provider.dart';
import '../translations.dart';

class BookmarkScreen extends ConsumerStatefulWidget {
  const BookmarkScreen({super.key});

  @override
  ConsumerState<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends ConsumerState<BookmarkScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- MODAL: Edit Bookmark ---
  void _showEditDialog(Bookmark bookmark, bool isBangla) {
    final TextEditingController nameController = TextEditingController(
      text: bookmark.name,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF8F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'বুকমার্ক সম্পাদনা করুন' : 'Edit Bookmark',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: isBangla ? 'বুকমার্কের নাম' : 'Bookmark Name',
              labelStyle: const TextStyle(color: Colors.black54),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF165d31)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                isBangla ? 'বাতিল' : 'Cancel',
                style: const TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {
                final newName = nameController.text.trim();
                if (newName.isNotEmpty) {
                  // Create an updated bookmark object with the same ID
                  final updatedBookmark = Bookmark(
                    id: bookmark.id,
                    name: newName,
                    surahName: bookmark.surahName,
                    page: bookmark.page,
                    date: bookmark.date,
                  );
                  ref
                      .read(bookmarkProvider.notifier)
                      .updateBookmark(updatedBookmark);
                  Navigator.pop(context);
                }
              },
              child: Text(
                isBangla ? 'সংরক্ষণ করুন' : 'Save',
                style: const TextStyle(
                  color: Color(0xFF165d31),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- MODAL: Delete Confirmation ---
  void _showDeleteDialog(Bookmark bookmark, bool isBangla) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF8F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'বুকমার্ক মুছুন' : 'Delete Bookmark',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          content: Text(
            isBangla
                ? 'আপনি কি নিশ্চিত যে আপনি "${bookmark.name}" মুছতে চান?'
                : 'Are you sure you want to delete "${bookmark.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                isBangla ? 'না' : 'No',
                style: const TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(bookmarkProvider.notifier).deleteBookmark(bookmark.id);
                Navigator.pop(context);
              },
              child: Text(
                isBangla ? 'হ্যাঁ' : 'Yes',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- MODAL: Bottom Sheet for Long Press ---
  void _showOptionsModal(Bookmark bookmark, bool isBangla) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFAF8F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              // Little grab handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.edit_rounded,
                  color: Color(0xFF165d31),
                ),
                title: Text(
                  isBangla ? 'সম্পাদনা করুন' : 'Edit Bookmark',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context); // Close bottom sheet
                  _showEditDialog(bookmark, isBangla); // Open edit dialog
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                ),
                title: Text(
                  isBangla ? 'মুছে ফেলুন' : 'Delete Bookmark',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.red,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context); // Close bottom sheet
                  _showDeleteDialog(bookmark, isBangla); // Open delete dialog
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = ref.watch(languageProvider);

    // 1. Get chronological list
    final allBookmarks = ref.watch(bookmarkProvider).reversed.toList();

    // 2. Filter list based on search query
    final filteredBookmarks = allBookmarks.where((b) {
      return b.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        // Slightly darker top bar (EBE4D8 is a slightly shaded version of FAF8F5)
        backgroundColor: const Color(0xFFEBE4D8),
        elevation: 0,
        title: Text(
          isBangla ? 'বুকমার্কসমূহ' : 'Bookmarks',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- SEARCH BAR ---
          Container(
            color: const Color(0xFFEBE4D8), // Matches the darker app bar
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: isBangla
                    ? 'বুকমার্ক অনুসন্ধান করুন...'
                    : 'Search bookmarks...',
                hintStyle: const TextStyle(color: Colors.black38),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Colors.black45,
                ),
                // X button only appears if there is text in the search bar
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          color: Colors.black45,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // --- BOOKMARK LIST ---
          Expanded(
            child: allBookmarks.isEmpty
                // Empty state if NO bookmarks exist at all
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.bookmark_border_rounded,
                          size: 64,
                          color: Colors.black26,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isBangla ? 'কোনো বুকমার্ক নেই।' : 'No bookmarks yet.',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isBangla
                              ? 'পড়ার সময় পৃষ্ঠাটি সেভ করতে\nবুকমার্ক আইকনে ট্যাপ করুন!'
                              : 'Tap the bookmark icon while\nreading to save a page!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black45,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredBookmarks.isEmpty
                // Empty state if search yields no results
                ? Center(
                    child: Text(
                      isBangla ? 'কোনো ফলাফল পাওয়া যায়নি' : 'No results found',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  )
                // The actual list of bookmarks
                : ListView.separated(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: filteredBookmarks.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Colors.black12),
                    itemBuilder: (context, index) {
                      final bookmark = filteredBookmarks[index];

                      // Format the page number text dynamically based on language.
                      // bookmark.page is the file number (page_N.webp); the
                      // cover page isn't in the file set, so the page shown
                      // to the user is one higher.
                      final pageWord = isBangla ? 'পৃষ্ঠা' : 'Page';
                      final pageNumStr = isBangla
                          ? AppTexts.toBanglaNumber(bookmark.page + 1)
                          : (bookmark.page + 1).toString();

                      return ListTile(
                        leading: const Icon(
                          Icons.bookmark,
                          color: Color(0xFF165d31),
                        ),
                        title: Text(
                          bookmark.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${bookmark.surahName} • ${bookmark.date}',
                        ),
                        trailing: Text(
                          '$pageWord $pageNumStr',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        // Long Press opens the Edit/Delete Modal
                        onLongPress: () =>
                            _showOptionsModal(bookmark, isBangla),
                        // Tap navigates to the page
                        onTap: () {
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
          ),
        ],
      ),
    );
  }
}
