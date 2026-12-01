import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/index/presentation/index_screen.dart';
import 'features/quran_reader/providers/language_provider.dart';
import 'features/quran_reader/providers/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MushafApp()));
}

class MushafApp extends ConsumerWidget {
  const MushafApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = ref.watch(languageProvider);
    final isDark = ref.watch(themeProvider);
    final palette = AppPalette(isDark);

    SystemChrome.setSystemUIOverlayStyle(
      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );

    return MaterialApp(
      title: 'Hafezi Al Quran',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFAF8F5),
        fontFamily: isBangla ? 'BanglaFont' : null,
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: Colors.black87),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: palette.background,
        fontFamily: isBangla ? 'BanglaFont' : null,
        appBarTheme: AppBarTheme(
          iconTheme: IconThemeData(color: palette.textPrimary),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: child!,
        );
      },
      home: const IndexScreen(),
    );
  }
}
