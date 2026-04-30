import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../quran_reader/presentation/reading_screen.dart';
import '../providers/metadata_provider.dart';
import '../../quran_reader/providers/last_read_provider.dart';
import '../../quran_reader/presentation/bookmark_screen.dart';
import '../../quran_reader/presentation/custom_bottom_nav.dart';

class IndexScreen extends ConsumerStatefulWidget {
  const IndexScreen({super.key});

  @override
  ConsumerState<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends ConsumerState<IndexScreen> {
  int _selectedIndex = 0;
  bool _isBangla = false;

  void _showSearchDialog() {
    final TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF8F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Go to Page',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: searchController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter page (1-611)',
              hintStyle: TextStyle(color: Colors.black38),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF8B6914)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {
                int? parsedPage = int.tryParse(searchController.text);
                if (parsedPage != null) {
                  int validPage = parsedPage;
                  if (validPage < 1) validPage = 1;
                  if (validPage > 611) validPage = 611;
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ReadingScreen(initialPage: validPage - 2),
                    ),
                  );
                }
              },
              child: const Text(
                'Go',
                style: TextStyle(
                  color: Color(0xFF8B6914),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                title: const Text(
                  'Hafezi Al-Quran',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                centerTitle: true,
                bottom: const TabBar(
                  indicatorColor: Colors.black87,
                  labelColor: Colors.black87,
                  unselectedLabelColor: Colors.black38,
                  tabs: [
                    Tab(text: 'SURAH'),
                    Tab(text: 'PARA'),
                  ],
                ),
              )
            : null, // Let BookmarkScreen render its own AppBar

        body: _selectedIndex == 0 ? _buildHomeBody() : const BookmarkScreen(),

        bottomNavigationBar: CustomBottomNav(
          selectedIndex: _selectedIndex,
          isBangla: _isBangla,
          onTabSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          onSearchTapped: _showSearchDialog,
          onLanguageTapped: () {
            setState(() {
              _isBangla = !_isBangla;
            });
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
                color: Colors.black87,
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
                  const Row(
                    children: [
                      Icon(Icons.menu_book, color: Colors.white70, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Last Read',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    lastRead?.surahName ?? 'Start Reading',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastRead != null
                        ? 'Page ${lastRead.page}'
                        : 'Al-Fatihah • Page 1',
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
              // SURAH LIST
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
                      final type =
                          surah.type[0].toUpperCase() + surah.type.substring(1);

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
                            '${surah.id}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          surah.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '$type • ${surah.ayahs} Ayahs',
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

              // PARA LIST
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
                            '${para['id']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          'Para ${para['id']}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          para['name'],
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
