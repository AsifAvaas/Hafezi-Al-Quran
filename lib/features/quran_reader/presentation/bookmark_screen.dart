import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'quick_settings_sheet.dart';
import 'reading_screen.dart';
import '../providers/bookmark_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/fuzzy_search.dart';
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

  void _showEditDialog(Bookmark bookmark, bool isBangla, AppPalette palette) {
    final TextEditingController nameController = TextEditingController(
      text: bookmark.name,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'বুকমার্ক সম্পাদনা করুন' : 'Edit Bookmark',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          content: TextField(
            controller: nameController,
            autofocus: true,
            style: TextStyle(color: palette.textPrimary),
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: isBangla ? 'বুকমার্কের নাম' : 'Bookmark Name',
              labelStyle: TextStyle(color: palette.textSecondary),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: palette.border),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: palette.accent),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                isBangla ? 'বাতিল' : 'Cancel',
                style: TextStyle(color: palette.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                final newName = nameController.text.trim();
                if (newName.isNotEmpty) {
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
                style: TextStyle(
                  color: palette.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(Bookmark bookmark, bool isBangla, AppPalette palette) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'বুকমার্ক মুছুন' : 'Delete Bookmark',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
          content: Text(
            isBangla
                ? 'আপনি কি নিশ্চিত যে আপনি "${bookmark.name}" মুছতে চান?'
                : 'Are you sure you want to delete "${bookmark.name}"?',
            style: TextStyle(color: palette.textPrimary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                isBangla ? 'না' : 'No',
                style: TextStyle(color: palette.textSecondary),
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
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showOptionsModal(Bookmark bookmark, bool isBangla, AppPalette palette) {
    showModalBottomSheet(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.edit_rounded, color: palette.accent),
                title: Text(
                  isBangla ? 'সম্পাদনা করুন' : 'Edit Bookmark',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: palette.textPrimary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showEditDialog(bookmark, isBangla, palette);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),
                title: Text(
                  isBangla ? 'মুছে ফেলুন' : 'Delete Bookmark',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.redAccent,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteDialog(bookmark, isBangla, palette);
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
    final isDark = ref.watch(themeProvider);
    final palette = AppPalette(isDark);

    final allBookmarks = ref.watch(bookmarkProvider).reversed.toList();

    final filteredBookmarks = _searchQuery.trim().isEmpty
        ? allBookmarks
        : allBookmarks.where((b) {
            return FuzzySearch.scoreSingle(_searchQuery, b.name) > 0 ||
                FuzzySearch.scoreSingle(_searchQuery, b.surahName) > 0;
          }).toList();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.headerBg,
        elevation: 0,
        title: Text(
          isBangla ? 'বুকমার্কসমূহ' : 'Bookmarks',
          style: TextStyle(
            color: palette.textPrimary,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: palette.accent,
              size: 22,
            ),
            tooltip: AppTexts.get('settings', isBangla),
            onPressed: () => showQuickSettingsSheet(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: palette.headerBg,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: palette.textPrimary),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: isBangla
                    ? 'বুকমার্ক অনুসন্ধান করুন...'
                    : 'Search bookmarks...',
                hintStyle: TextStyle(color: palette.textMuted),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: palette.textMuted,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear_rounded,
                          color: palette.textMuted,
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
                fillColor: palette.inputFill,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: allBookmarks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 64,
                          color: palette.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isBangla ? 'কোনো বুকমার্ক নেই।' : 'No bookmarks yet.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isBangla
                              ? 'পড়ার সময় পৃষ্ঠাটি সেভ করতে\nবুকমার্ক আইকনে ট্যাপ করুন!'
                              : 'Tap the bookmark icon while\nreading to save a page!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredBookmarks.isEmpty
                ? Center(
                    child: Text(
                      isBangla ? 'কোনো ফলাফল পাওয়া যায়নি' : 'No results found',
                      style: TextStyle(color: palette.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: filteredBookmarks.length,
                    separatorBuilder: (context, index) =>
                        Divider(color: palette.divider),
                    itemBuilder: (context, index) {
                      final bookmark = filteredBookmarks[index];
                      final pageWord = isBangla ? 'পৃষ্ঠা' : 'Page';
                      final pageNumStr = isBangla
                          ? AppTexts.toBanglaNumber(bookmark.page + 1)
                          : (bookmark.page + 1).toString();

                      return ListTile(
                        leading: Icon(Icons.bookmark, color: palette.accent),
                        title: Text(
                          bookmark.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${bookmark.surahName} • ${bookmark.date}',
                          style: TextStyle(color: palette.textSecondary),
                        ),
                        trailing: Text(
                          '$pageWord $pageNumStr',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: palette.textSecondary,
                          ),
                        ),
                        onLongPress: () =>
                            _showOptionsModal(bookmark, isBangla, palette),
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
