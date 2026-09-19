import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../index/providers/metadata_provider.dart';
import '../providers/language_provider.dart';
import 'reading_screen.dart';
import '../translations.dart';

class GlobalSearchDialog extends ConsumerStatefulWidget {
  const GlobalSearchDialog({super.key});

  @override
  ConsumerState<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends ConsumerState<GlobalSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _suggestions = [];

  // Helper to convert Bengali digits (১২৩) to English digits (123) for math logic
  String _toEnglishNumber(String input) {
    const bangla = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    String text = input;
    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(bangla[i], english[i]);
    }
    return text;
  }

  void _onSearchChanged(String query, List<dynamic> allSurahs) {
    if (query.trim().isEmpty) {
      setState(() => _suggestions = []);
      return;
    }

    String englishQuery = _toEnglishNumber(query);

    // If it's a number, clear suggestions (user wants to go to a page)
    if (int.tryParse(englishQuery) != null) {
      setState(() => _suggestions = []);
      return;
    }

    // Otherwise, it's text. Filter the Surahs by English OR Bengali name!
    setState(() {
      _suggestions = allSurahs.where((surah) {
        final nameEn = surah.name.toLowerCase();
        final nameBn = surah.nameBn;
        final q = query.toLowerCase();
        return nameEn.contains(q) || nameBn.contains(q);
      }).toList();
    });
  }

  void _submitNumericSearch() {
    String englishQuery = _toEnglishNumber(_searchController.text);
    int? page = int.tryParse(englishQuery);

    if (page != null) {
      // Displayed/typed page numbers run 2-612 (the cover page was left out
      // of the asset files, so file page_1.webp is displayed as "page 2").
      int validPage = page;
      if (validPage < 2) validPage = 2;
      if (validPage > 612) validPage = 612;

      Navigator.pop(context); // Close Dialog
      Navigator.push(
        context,
        MaterialPageRoute(
          // initialPage is 0-indexed against the file list: displayed page
          // 2 (file page_1.webp) is index 0, so subtract 2.
          builder: (context) => ReadingScreen(initialPage: validPage - 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = ref.watch(languageProvider);
    final surahData = ref.watch(surahMetadataProvider);

    return AlertDialog(
      backgroundColor: const Color(0xFFFAF8F5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        isBangla ? 'অনুসন্ধান করুন' : 'Search',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        // --- FIX: Wrapped the Column in a SingleChildScrollView ---
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: isBangla
                      ? 'পৃষ্ঠা নম্বর বা সূরার নাম লিখুন...'
                      : 'Enter page or Surah name...',
                  hintStyle: const TextStyle(
                    color: Colors.black38,
                    fontSize: 14,
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF165d31)),
                  ),
                ),
                onChanged: (value) {
                  // Safely extract the loaded list of Surahs to filter
                  surahData.maybeWhen(
                    data: (surahs) => _onSearchChanged(value, surahs),
                    orElse: () {},
                  );
                },
                onSubmitted: (_) => _submitNumericSearch(), // User hit 'Enter'
              ),

              // --- DYNAMIC SUGGESTIONS LIST ---
              if (_suggestions.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(
                    maxHeight: 250,
                  ), // Prevent dialog from growing too tall
                  margin: const EdgeInsets.only(top: 12),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _suggestions.length,
                    itemBuilder: (context, index) {
                      final surah = _suggestions[index];
                      final displayName = isBangla ? surah.nameBn : surah.name;
                      final displayPage = isBangla
                          ? AppTexts.toBanglaNumber(surah.startPage)
                          : surah.startPage.toString();

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.menu_book,
                          color: Color(0xFF165d31),
                          size: 20,
                        ),
                        title: Text(
                          displayName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Text(
                          isBangla
                              ? 'পৃষ্ঠা $displayPage'
                              : 'Page $displayPage',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () {
                          // User clicked a Surah suggestion!
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReadingScreen(
                                initialPage: surah.startPage - 1,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
            ],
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
          onPressed: _submitNumericSearch,
          child: Text(
            isBangla ? 'যান' : 'Go',
            style: const TextStyle(
              color: Color(0xFF165d31),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
