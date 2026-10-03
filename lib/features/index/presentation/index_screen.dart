import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../quran_reader/presentation/reading_screen.dart';
import '../providers/metadata_provider.dart';
import '../../quran_reader/providers/last_read_provider.dart';
import '../../quran_reader/presentation/bookmark_screen.dart';
import '../../quran_reader/presentation/custom_bottom_nav.dart';
import '../../quran_reader/presentation/search_dialog.dart';
import '../../quran_reader/providers/language_provider.dart';
import '../../quran_reader/translations.dart';

class IndexScreen extends ConsumerStatefulWidget {
  const IndexScreen({super.key});

  @override
  ConsumerState<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends ConsumerState<IndexScreen> {
  int _selectedIndex = 0;

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => const GlobalSearchDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = ref.watch(languageProvider);
    // We wrap the ENTIRE Scaffold in the TabController so the AppBar can see it.
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),

        // FIX: The AppBar is safely back inside the Scaffold.
        // It dynamically hides itself if we switch to the Bookmark tab.
        appBar: _selectedIndex == 0
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icon/Quran_App_Icon.png',
                      width: 28,
                      height: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppTexts.get('appTitle', isBangla),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                centerTitle: true,
                bottom: TabBar(
                  indicatorColor: Colors.black87,
                  labelColor: Colors.black87,
                  unselectedLabelColor: Colors.black38,
                  tabs: [
                    Tab(text: AppTexts.get('tabSurah', isBangla)),
                    Tab(text: AppTexts.get('tabPara', isBangla)),
                  ],
                ),
              )
            : null, // Let BookmarkScreen render its own AppBar
        // --- CHANGED THIS SECTION ---
        body: Stack(
          children: [
            // 1. INVISIBLE WIDGET TO PRE-WARM THE FONT
            const Offstage(
              child: Text(
                'অ',
                style: TextStyle(fontFamily: 'BanglaFont'),
              ), // Make sure 'BanglaFont' matches your pubspec.yaml!
            ),

            // 2. YOUR NORMAL BODY CONTENT
            _selectedIndex == 0 ? _buildHomeBody() : const BookmarkScreen(),
          ],
        ),

        // -----------------------------
        bottomNavigationBar: CustomBottomNav(
          selectedIndex: _selectedIndex,
          isBangla: isBangla,
          onTabSelected: (index) => setState(() => _selectedIndex = index),
          onSearchTapped: _showSearchDialog,
          onLanguageTapped: () {
            ref.read(languageProvider.notifier).toggleLanguage();
          },
        ),
      ),
    );
  }

  // The Column is now perfectly safe because it doesn't contain an AppBar!
  Widget _buildHomeBody() {
    final surahData = ref.watch(surahMetadataProvider);
    final paraData = ref.watch(paraMetadataProvider);
    final lastRead = ref.watch(lastReadProvider);
    final isBangla = ref.watch(languageProvider);
    String displaySurahName = AppTexts.get('startReading', isBangla);
    String lastReadSubtitle;
    if (lastRead != null) {
      // Translate the word "Page" and the actual page number.
      // lastRead.page is the file number (page_N.webp); the cover page was
      // left out of the file set, so the page shown to the user is one higher.
      String pageWord = AppTexts.get('page', isBangla);
      String pageNum = isBangla
          ? AppTexts.toBanglaNumber(lastRead.page + 1)
          : (lastRead.page + 1).toString();
      lastReadSubtitle = '$pageWord $pageNum';
    } else {
      // Fallback if no last read exists
      lastReadSubtitle = isBangla
          ? 'আল-ফাতিহা • পৃষ্ঠা ২'
          : 'Al-Fatihah • Page 2';
    }
    if (lastRead != null) {
      displaySurahName = surahData.maybeWhen(
        data: (surahs) {
          String name = lastRead.surahName; // Fallback to saved name
          for (var surah in surahs) {
            // Find which Surah this page belongs to
            if (surah.startPage <= lastRead.page) {
              name = isBangla ? surah.nameBn : surah.name;
            } else {
              break;
            }
          }
          return name;
        },
        orElse: () => lastRead.surahName, // Fallback if data is loading
      );
    }
    return Column(
      children: [
        // Dynamic Hero Section: Resume Reading Card
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: GestureDetector(
            onTap: () {
              final targetPage = lastRead?.page ?? 1;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ReadingScreen(initialPage: targetPage - 1),
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Color(0xFF165D31),
                borderRadius: BorderRadius.circular(16.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book, color: Colors.white70, size: 20),
                      SizedBox(width: 8),
                      Text(
                        AppTexts.get('lastRead', isBangla),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    displaySurahName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    lastReadSubtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Tab Bar Views (Surah and Para Lists)
        Expanded(
          child: TabBarView(
            children: [
              // ─── SURAH LIST ──────────────────────────────────────────────
              surahData.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.black87),
                ),
                error: (err, stack) => Center(child: Text('Error: $err')),
                data: (surahs) {
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: surahs.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Colors.black12, height: 1),
                    itemBuilder: (context, index) {
                      final surah = surahs[index];

                      // 1. Translate Makkah / Madinah
                      final typeEn =
                          surah.type[0].toUpperCase() + surah.type.substring(1);
                      final typeBn = surah.type.toLowerCase() == 'makkah'
                          ? 'মাক্কী'
                          : 'মাদানী';
                      final displayType = isBangla ? typeBn : typeEn;

                      // 2. Translate Ayahs Count
                      final ayahsCount = isBangla
                          ? '${AppTexts.toBanglaNumber(surah.ayahs)} আয়াত'
                          : '${surah.ayahs} Ayahs';

                      // 3. Get proper Name and ID
                      // Make sure your Surah model has nameBn added to it!
                      final surahName = isBangla ? surah.nameBn : surah.name;
                      // final surahName = surah.name;
                      final surahId = isBangla
                          ? AppTexts.toBanglaNumber(surah.id)
                          : '${surah.id}';

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black12,
                          ),
                          child: Text(
                            surahId, // Translated ID
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          surahName, // Translated Name
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '$displayType • $ayahsCount', // Translated Subtitle
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Text(
                          surah.arabic,
                          style: const TextStyle(
                            fontFamily: 'Uthmani',
                            fontSize: 24,
                            color: Colors.black87,
                          ),
                        ),
                        onTap: () {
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
                  );
                },
              ),

              // ─── PARA LIST ───────────────────────────────────────────────
              paraData.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.black87),
                ),
                error: (err, stack) => Center(child: Text('Error: $err')),
                data: (paras) {
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: paras.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Colors.black12, height: 1),
                    itemBuilder: (context, index) {
                      final para = paras[index];

                      // Because paras is a Map (not a custom class), we can grab name_bn directly
                      final paraIdNum = para['id'] as int;
                      final paraIdStr = isBangla
                          ? AppTexts.toBanglaNumber(paraIdNum)
                          : '$paraIdNum';

                      // Translate Title and Name
                      final paraTitle = isBangla
                          ? 'পারা $paraIdStr'
                          : 'Para $paraIdNum';
                      final paraName = isBangla
                          ? para['name_bn']
                          : para['name'];
                      // final paraName = para['name'];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black12,
                          ),
                          child: Text(
                            paraIdStr, // Translated ID
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          paraTitle, // Translated Title (e.g., পারা ১)
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          paraName, // Translated Phonetic Name
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: Colors.black38,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReadingScreen(
                                initialPage: para['start_page'] - 1,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
