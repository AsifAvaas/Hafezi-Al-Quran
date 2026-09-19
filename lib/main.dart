import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/index/presentation/index_screen.dart'; // 1. Import Index Screen
import 'features/quran_reader/providers/language_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MushafApp()));
}

class MushafApp extends ConsumerWidget {
  const MushafApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = ref.watch(languageProvider);
    return MaterialApp(
      title: 'Hafezi Al-Quran',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF8F5),
        fontFamily: isBangla ? 'BanglaFont' : null,
        // Make sure AppBar defaults match our minimal theme
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: Colors.black87),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection
              .ltr, // Switch app base to LTR for standard English UI
          child: child!,
        );
      },
      home: const IndexScreen(), // 2. Set home to IndexScreen
    );
  }
}
