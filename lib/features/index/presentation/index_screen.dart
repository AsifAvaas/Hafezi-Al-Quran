import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../quran_reader/presentation/reading_screen.dart';
import '../providers/metadata_provider.dart';

class IndexScreen extends ConsumerWidget {
  const IndexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the metadata provider to get our 114 Surahs
    final surahData = ref.watch(surahMetadataProvider);

    return DefaultTabController(
      length: 2, // Two tabs: Surah and Juz
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Mushaf Minimal',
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
              Tab(text: 'JUZ'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Hero Section: Resume Reading Card
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: GestureDetector(
                onTap: () {
                  // For V1, this jumps to Page 2 (Al-Baqarah) as a placeholder.
                  // We will make this dynamic with SharedPreferences later.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReadingScreen(initialPage: 1),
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
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.menu_book,
                            color: Colors.white70,
                            size: 20,
                          ),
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
                      SizedBox(height: 12),
                      Text(
                        'Al-Baqarah',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Page 2',
                        style: TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Tab Bar Views (The Lists)
            Expanded(
              child: TabBarView(
                children: [
                  // TAB 1: Real Surah List from Provider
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

                          // Capitalize the first letter of Makkah/Madinah
                          final type =
                              surah.type[0].toUpperCase() +
                              surah.type.substring(1);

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
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              surah.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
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
                                fontFamily:
                                    'Uthmani', // Madinah font for the Arabic name
                                fontSize: 24,
                                color: Colors.black87,
                              ),
                            ),
                            onTap: () {
                              // Arrays in programming are 0-indexed.
                              // So Page 1 in the book is index 0 in our JSON array.
                              final pageIndex = surah.startPage - 1;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ReadingScreen(initialPage: pageIndex),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),

                  // TAB 2: Juz List (Dummy UI for now)
                  ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: 30,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(
                          'Juz ${index + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: Colors.black38,
                        ),
                        onTap: () {
                          // Placeholder tap interaction
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
