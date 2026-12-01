import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../quran_reader/presentation/reading_screen.dart';
import '../providers/metadata_provider.dart';
import '../../quran_reader/providers/last_read_provider.dart';
import '../../quran_reader/presentation/bookmark_screen.dart';
import '../../quran_reader/presentation/custom_bottom_nav.dart';
import '../../quran_reader/presentation/quick_settings_sheet.dart';
import '../../quran_reader/presentation/search_dialog.dart';
import '../../quran_reader/providers/language_provider.dart';
import '../../quran_reader/providers/theme_provider.dart';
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
    final isDark = ref.watch(themeProvider);
    final palette = AppPalette(isDark);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: _selectedIndex == 0
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                toolbarHeight: 62,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        isDark
                            ? 'assets/icon/Quran_App_Icon_Dark.png'
                            : 'assets/icon/Quran_App_Icon_Light.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      AppTexts.get('appTitle', isBangla),
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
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
                bottom: TabBar(
                  indicatorColor: palette.accent,
                  labelColor: palette.textPrimary,
                  unselectedLabelColor: palette.textMuted,
                  dividerColor: palette.border,
                  tabs: [
                    Tab(text: AppTexts.get('tabSurah', isBangla)),
                    Tab(text: AppTexts.get('tabPara', isBangla)),
                  ],
                ),
              )
            : null,
        body: Stack(
          children: [
            const Offstage(
              child: Text(
                'অ',
                style: TextStyle(fontFamily: 'BanglaFont'),
              ),
            ),
            _selectedIndex == 0
                ? _buildHomeBody(palette)
                : const BookmarkScreen(),
          ],
        ),
        bottomNavigationBar: CustomBottomNav(
          selectedIndex: _selectedIndex,
          isBangla: isBangla,
          isDark: isDark,
          onTabSelected: (index) => setState(() => _selectedIndex = index),
          onSearchTapped: _showSearchDialog,
        ),
      ),
    );
  }

  Widget _buildHomeBody(AppPalette palette) {
    final surahData = ref.watch(surahMetadataProvider);
    final paraData = ref.watch(paraMetadataProvider);
    final lastRead = ref.watch(lastReadProvider);
    final isBangla = ref.watch(languageProvider);

    String displaySurahName = AppTexts.get('startReading', isBangla);
    String lastReadSubtitle;
    if (lastRead != null) {
      String pageWord = AppTexts.get('page', isBangla);
      String pageNum = isBangla
          ? AppTexts.toBanglaNumber(lastRead.page + 1)
          : (lastRead.page + 1).toString();
      lastReadSubtitle = '$pageWord $pageNum';
    } else {
      lastReadSubtitle = isBangla
          ? 'আল-ফাতিহা • পৃষ্ঠা ২'
          : 'Al-Fatihah • Page 2';
    }
    if (lastRead != null) {
      displaySurahName = surahData.maybeWhen(
        data: (surahs) {
          String name = lastRead.surahName;
          for (var surah in surahs) {
            if (surah.startPage <= lastRead.page) {
              name = isBangla ? surah.nameBn : surah.name;
            } else {
              break;
            }
          }
          return name;
        },
        orElse: () => lastRead.surahName,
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
                color: palette.heroCardBg,
                borderRadius: BorderRadius.circular(16.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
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
                      const Icon(
                        Icons.menu_book,
                        color: Colors.white70,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppTexts.get('lastRead', isBangla),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displaySurahName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastReadSubtitle,
                    style: const TextStyle(color: Colors.white60, fontSize: 14),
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
                loading: () => Center(
                  child: CircularProgressIndicator(color: palette.accent),
                ),
                error: (err, stack) => Center(
                  child: Text(
                    'Error: $err',
                    style: TextStyle(color: palette.textPrimary),
                  ),
                ),
                data: (surahs) {
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: surahs.length,
                    separatorBuilder: (context, index) =>
                        Divider(color: palette.divider, height: 1),
                    itemBuilder: (context, index) {
                      final surah = surahs[index];

                      final typeEn =
                          surah.type[0].toUpperCase() + surah.type.substring(1);
                      final typeBn = surah.type.toLowerCase() == 'makkah'
                          ? 'মাক্কী'
                          : 'মাদানী';
                      final displayType = isBangla ? typeBn : typeEn;

                      final ayahsCount = isBangla
                          ? '${AppTexts.toBanglaNumber(surah.ayahs)} আয়াত'
                          : '${surah.ayahs} Ayahs';

                      final surahName = isBangla ? surah.nameBn : surah.name;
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
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.badgeBg,
                          ),
                          child: Text(
                            surahId,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        title: Text(
                          surahName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '$displayType • $ayahsCount',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Text(
                          surah.arabic,
                          style: TextStyle(
                            fontFamily: 'Uthmani',
                            fontSize: 24,
                            color: palette.textPrimary,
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
                loading: () => Center(
                  child: CircularProgressIndicator(color: palette.accent),
                ),
                error: (err, stack) => Center(
                  child: Text(
                    'Error: $err',
                    style: TextStyle(color: palette.textPrimary),
                  ),
                ),
                data: (paras) {
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: paras.length,
                    separatorBuilder: (context, index) =>
                        Divider(color: palette.divider, height: 1),
                    itemBuilder: (context, index) {
                      final para = paras[index];
                      final paraIdNum = para['id'] as int;
                      final paraIdStr = isBangla
                          ? AppTexts.toBanglaNumber(paraIdNum)
                          : '$paraIdNum';

                      final paraTitle = isBangla
                          ? 'পারা $paraIdStr'
                          : 'Para $paraIdNum';
                      final paraName = isBangla
                          ? para['name_bn']
                          : para['name'];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.badgeBg,
                          ),
                          child: Text(
                            paraIdStr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        title: Text(
                          paraTitle,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          paraName,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: palette.textMuted,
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
