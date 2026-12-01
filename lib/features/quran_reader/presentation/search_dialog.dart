import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../index/providers/metadata_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/fuzzy_search.dart';
import 'reading_screen.dart';
import '../translations.dart';

class GlobalSearchDialog extends ConsumerStatefulWidget {
  final ValueChanged<int>? onFilePageSelected;

  const GlobalSearchDialog({super.key, this.onFilePageSelected});

  @override
  ConsumerState<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends ConsumerState<GlobalSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToFilePage(int filePage) {
    final clamped = filePage.clamp(1, 611);
    Navigator.pop(context);
    if (widget.onFilePageSelected != null) {
      widget.onFilePageSelected!(clamped);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ReadingScreen(initialPage: clamped - 1),
        ),
      );
    }
  }

  void _submitSearch(List<ScoredSearchItem> suggestions) {
    final englishQuery = FuzzySearch.toEnglishDigits(_query.trim());
    final int? page = int.tryParse(englishQuery);

    if (page != null) {
      // Displayed/typed page numbers run 2-612 (file page_1.webp is "page 2").
      final int validPage = page.clamp(2, 612);
      _navigateToFilePage(validPage - 1);
      return;
    }

    if (suggestions.isNotEmpty) {
      _navigateToFilePage(suggestions.first.startPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = ref.watch(languageProvider);
    final isDark = ref.watch(themeProvider);
    final palette = AppPalette(isDark);
    final surahData = ref.watch(surahMetadataProvider);
    final paraData = ref.watch(paraMetadataProvider);

    final surahs = surahData.maybeWhen(
      data: (s) => s,
      orElse: () => const <Surah>[],
    );
    final paras = paraData.maybeWhen(
      data: (p) => p,
      orElse: () => const <Map<String, dynamic>>[],
    );

    final String trimmed = _query.trim();
    final bool isPureNumber =
        trimmed.isNotEmpty &&
        int.tryParse(FuzzySearch.toEnglishDigits(trimmed)) != null;

    // Keep the exact original Search Dialog behavior & UI:
    // Pure numbers stay compact for page jump via Go/Enter; text queries show
    // fuzzy-matched Surahs and Paras in the suggestion list below!
    final List<ScoredSearchItem> suggestions = (trimmed.isEmpty || isPureNumber)
        ? const []
        : FuzzySearch.searchAll(query: trimmed, surahs: surahs, paras: paras);

    return AlertDialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        isBangla ? 'অনুসন্ধান করুন' : 'Search',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: palette.textPrimary,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  hintText: isBangla
                      ? 'পৃষ্ঠা নম্বর, সূরা বা পারার নাম লিখুন...'
                      : 'Enter page, Surah or Para name...',
                  hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.border),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.accent),
                  ),
                ),
                onChanged: (value) => setState(() => _query = value),
                onSubmitted: (_) => _submitSearch(suggestions),
              ),

              // --- DYNAMIC SUGGESTIONS LIST (Same original UI) ---
              if (suggestions.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  margin: const EdgeInsets.only(top: 12),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: suggestions.length,
                    itemBuilder: (context, index) {
                      final item = suggestions[index];
                      final int displayPageNum = item.startPage + 1;
                      final String displayPage = isBangla
                          ? AppTexts.toBanglaNumber(displayPageNum)
                          : displayPageNum.toString();

                      final String displayName;
                      if (item.isPara) {
                        final para = item.para!;
                        final int paraId = para['id'] as int;
                        final String paraIdStr = isBangla
                            ? AppTexts.toBanglaNumber(paraId)
                            : '$paraId';
                        final String paraName = isBangla
                            ? (para['name_bn'] as String)
                            : (para['name'] as String);
                        displayName = isBangla
                            ? 'পারা $paraIdStr • $paraName'
                            : 'Para $paraId • $paraName';
                      } else {
                        final surah = item.surah!;
                        displayName = isBangla ? surah.nameBn : surah.name;
                      }

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.menu_book,
                          color: palette.accent,
                          size: 20,
                        ),
                        title: Text(
                          displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        trailing: Text(
                          isBangla
                              ? 'পৃষ্ঠা $displayPage'
                              : 'Page $displayPage',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => _navigateToFilePage(item.startPage),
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
            style: TextStyle(color: palette.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => _submitSearch(suggestions),
          child: Text(
            isBangla ? 'যান' : 'Go',
            style: TextStyle(
              color: palette.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
