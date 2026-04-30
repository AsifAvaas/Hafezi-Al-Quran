import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../quran_reader/presentation/reading_screen.dart';
import '../providers/metadata_provider.dart';

class IndexScreen extends ConsumerWidget {
  const IndexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch BOTH providers now
    final surahData = ref.watch(surahMetadataProvider);
    final paraData = ref.watch(paraMetadataProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        appBar: AppBar(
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
        ),
        body: Column(
          children: [
            // Hero Section: Resume Reading Card
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReadingScreen(
                        initialPage: 1,
                      ), // Index 1 is Page 2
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
                  // TAB 1: SURAH LIST (Unchanged)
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
                                fontFamily: 'Uthmani',
                                fontSize: 24,
                                color: Colors.black87,
                              ),
                            ),
                            onTap: () {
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

                  // TAB 2: PARA LIST (Now connected to JSON)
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              'Para ${para['id']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              para['name'], // Shows the phonetics of the Para name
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
                              // Exactly the same logic! JSON physical page minus 1.
                              final pageIndex = para['start_page'] - 1;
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
