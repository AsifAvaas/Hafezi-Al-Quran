import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/quran_provider.dart';

class ReadingScreen extends ConsumerWidget {
  const ReadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider we just created
    final pagesAsyncValue = ref.watch(quranPagesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5), // Traditional paper color
      // Handle the Async states beautifully
      body: pagesAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (pages) {
          // The PageView enables smooth horizontal swiping
          return PageView.builder(
            itemCount: pages.length,
            // Reading direction is RTL, but page swiping should feel natural.
            // Some apps reverse the index for Arabic, but PageView inside Directionality usually handles it.
            itemBuilder: (context, index) {
              final List<String> pageLines = pages[index];

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 24.0,
                  ),
                  // The Column that holds exactly 15 lines
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: pageLines.map((lineText) {
                      return Expanded(
                        child: FittedBox(
                          fit:
                              BoxFit.scaleDown, // The secret to perfect margins
                          alignment: Alignment.center,
                          child: Text(
                            lineText,
                            style: const TextStyle(
                              fontFamily:
                                  'Uthmani', // Make sure this matches pubspec.yaml
                              fontSize: 32, // Base size, FittedBox adjusts it
                              height: 1.5,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
