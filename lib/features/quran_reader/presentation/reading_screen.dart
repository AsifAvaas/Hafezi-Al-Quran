import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../index/providers/metadata_provider.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  final int initialPage;

  const ReadingScreen({super.key, required this.initialPage});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  late final ScrollController _scrollController;

  // Notifier to hold the current page (1-611) so we can update the
  // top bar and slider without rebuilding the heavy image list.
  late final ValueNotifier<int> _currentPageNotifier;

  bool _isBarVisible = true;
  double _prevScrollOffset = 0.0;
  bool _didInitialScroll = false;

  static const double _pageAspectRatio = 1.415;
  static const int _totalPages = 611;

  @override
  void initState() {
    super.initState();
    // initialPage is 0-indexed (from arrays). Physical page is initialPage + 1.
    _currentPageNotifier = ValueNotifier<int>(widget.initialPage + 1);
    _scrollController = ScrollController()..addListener(_onScroll);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  }

  // ---------------------------------------------------------------------------
  // Scroll Listener
  // ---------------------------------------------------------------------------
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final offset = _scrollController.offset;
    final delta = offset - _prevScrollOffset;

    // 1. Hide/Show Top Bar logic
    if (delta > 8 && _isBarVisible) {
      setState(() => _isBarVisible = false);
    } else if (delta < -8 && !_isBarVisible) {
      setState(() => _isBarVisible = true);
    }
    _prevScrollOffset = offset;

    // 2. Calculate current page and update the notifier
    final screenWidth = MediaQuery.of(context).size.width;
    final itemHeight = screenWidth * _pageAspectRatio;

    int newPage = (offset / itemHeight).round() + 1;
    newPage = newPage.clamp(1, _totalPages);

    if (_currentPageNotifier.value != newPage) {
      _currentPageNotifier.value = newPage;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _currentPageNotifier.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Surah Name Calculation Logic
  // ---------------------------------------------------------------------------
  String _getCurrentSurahName(
    int currentPage,
    AsyncValue<List<dynamic>> surahData,
  ) {
    return surahData.maybeWhen(
      data: (surahs) {
        String currentName = '';
        // Loop through the Surahs. Because they are in order, the last one
        // we find with a startPage <= currentPage is the correct one.
        for (var surah in surahs) {
          if (surah.startPage <= currentPage) {
            currentName = surah.name;
          } else {
            break; // We've gone past the current page, stop looking
          }
        }
        return currentName.isEmpty ? 'Hafezi Quran' : currentName;
      },
      orElse: () => 'Hafezi Quran', // Fallback if data is loading/error
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  void _jumpToPage(int pageNumber) {
    final itemHeight = MediaQuery.of(context).size.width * _pageAspectRatio;
    // jumpTo takes an exact pixel offset. (pageNumber - 1) gets the 0-based index.
    _scrollController.jumpTo((pageNumber - 1) * itemHeight);
  }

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
            decoration: InputDecoration(
              hintText: 'Enter page (1-$_totalPages)',
              hintStyle: const TextStyle(color: Colors.black38),
              focusedBorder: const UnderlineInputBorder(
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
                int? page = int.tryParse(searchController.text);
                if (page != null) {
                  // Catch out-of-bounds numbers
                  if (page < 1) page = 1;
                  if (page > _totalPages) page = _totalPages;

                  Navigator.pop(context);
                  _jumpToPage(page - 1);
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

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenWidth = mq.size.width;
    final statusBarHeight = mq.padding.top;
    final itemHeight = screenWidth * _pageAspectRatio;

    // Read the Surah metadata from Riverpod so we can calculate the name
    final surahData = ref.watch(surahMetadataProvider);

    if (!_didInitialScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_didInitialScroll && _scrollController.hasClients) {
          _scrollController.jumpTo(widget.initialPage * itemHeight);
          _didInitialScroll = true;
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: Stack(
        children: [
          // ── Continuous Page List ──────────────────────────────────────────
          ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            itemCount: _totalPages,
            itemExtent: itemHeight,
            itemBuilder: (context, index) {
              final pageNumber = index + 1;
              return Image.asset(
                'assets/images/quran_pages/page_$pageNumber.webp',
                width: screenWidth,
                height: itemHeight,
                fit: BoxFit.fill,
                gaplessPlayback: true,
              );
            },
          ),

          // ── Custom Vertical Fast-Scroll Slider ───────────────────────────
          Positioned(
            right: 4,
            top: 120, // Starts below the Top Bar
            bottom: 40, // Ends slightly above the bottom
            width: 40, // Width of the touch target
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  // When the user drags the slider, calculate percentage and jump
                  onVerticalDragUpdate: (details) {
                    double dy = details.localPosition.dy;
                    double percentage = (dy / constraints.maxHeight).clamp(
                      0.0,
                      1.0,
                    );
                    int targetPage =
                        (percentage * (_totalPages - 1)).round() + 1;
                    _jumpToPage(targetPage);
                  },
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, child) {
                      // Calculate where the thumb should be vertically
                      double percentage = (currentPage - 1) / (_totalPages - 1);
                      double thumbHeight = 36;
                      double thumbY =
                          percentage * (constraints.maxHeight - thumbHeight);

                      return Stack(
                        children: [
                          // Invisible hit-box for the track
                          Container(color: Colors.transparent),

                          // The Golden Thumb with Page Number
                          Positioned(
                            top: thumbY,
                            right: 0,
                            height: thumbHeight,
                            width: 36,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF8B6914).withOpacity(0.9),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${currentPage + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // ── Animated Top Bar ─────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedSlide(
              offset: _isBarVisible ? Offset.zero : const Offset(0, -1),
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeInOut,
              child: ValueListenableBuilder<int>(
                valueListenable: _currentPageNotifier,
                builder: (context, page, child) {
                  return _TopBar(
                    statusBarHeight: statusBarHeight,
                    surahName: _getCurrentSurahName(page, surahData),
                    onBack: () => Navigator.of(context).pop(),
                    onBookmark: () {
                      // TODO: Implement bookmark
                    },
                    onSearch:
                        _showSearchDialog, // Connects to the dialog function
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Top bar widget
// =============================================================================

class _TopBar extends StatelessWidget {
  final double statusBarHeight;
  final String surahName;
  final VoidCallback onBack;
  final VoidCallback onBookmark;
  final VoidCallback onSearch;

  const _TopBar({
    required this.statusBarHeight,
    required this.surahName,
    required this.onBack,
    required this.onBookmark,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: EdgeInsets.only(top: statusBarHeight),
          decoration: const BoxDecoration(
            color: Color(0xEEFAF8F5),
            border: Border(
              bottom: BorderSide(color: Color(0xFFE5D9C8), width: 0.8),
            ),
          ),
          child: SizedBox(
            height: 56,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _TopBarButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  semanticLabel: 'Back',
                  onTap: onBack,
                ),

                // Centered Surah Name
                Expanded(
                  child: Text(
                    surahName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),

                _TopBarButton(
                  icon: Icons.bookmark_border_rounded,
                  semanticLabel: 'Bookmark',
                  onTap: onBookmark,
                ),

                const SizedBox(width: 2),

                _TopBarButton(
                  icon: Icons.search_rounded,
                  semanticLabel: 'Search',
                  onTap: onSearch,
                ),

                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Reusable icon button
// =============================================================================

class _TopBarButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  const _TopBarButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: const Color(0x22C9A227),
          highlightColor: const Color(0x11C9A227),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              icon,
              size: 22,
              color: const Color(0xFF8B6914), // warm gold
            ),
          ),
        ),
      ),
    );
  }
}
