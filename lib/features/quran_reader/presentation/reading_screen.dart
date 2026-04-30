import 'package:flutter/material.dart';

class ReadingScreen extends StatefulWidget {
  final int initialPage;

  const ReadingScreen({super.key, required this.initialPage});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    // Start the PageView at the exact index passed from the IndexScreen
    _pageController = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A soft, paper-like background color
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: PageView.builder(
        controller: _pageController,
        // reverse: true makes the swiping Right-to-Left, which is correct for Arabic!
        reverse: true,
        itemCount: 611, // The exact number of pages in the Hafezi Mushaf
        itemBuilder: (context, index) {
          // The PageView counts 0 to 610.
          // We add 1 so it asks for 'page_1.webp' to 'page_611.webp'
          final pageNumber = index + 1;

          return SafeArea(
            child: InteractiveViewer(
              // InteractiveViewer gives you pinch-to-zoom for free!
              maxScale: 4.0,
              child: Center(
                child: Image.asset(
                  'assets/images/quran_pages/page_$pageNumber.webp',
                  fit: BoxFit
                      .contain, // Ensures the whole page fits on the screen
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
