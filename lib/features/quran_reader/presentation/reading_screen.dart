import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../index/providers/metadata_provider.dart';
import '../providers/last_read_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/language_provider.dart'; // Language state
import '../translations.dart'; // For number conversion

class ReadingScreen extends ConsumerStatefulWidget {
  final int initialPage;

  const ReadingScreen({super.key, required this.initialPage});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen>
    with WidgetsBindingObserver {
  late final ScrollController _scrollController;
  late final ValueNotifier<int> _currentPageNotifier;

  bool _isBarVisible = true;
  double _prevScrollOffset = 0.0;
  bool _didInitialScroll = false;
  Timer? _persistDebounce;

  late final TransformationController _zoomController;
  bool _isZoomed = false;
  int _activePointers = 0;

  static const double _pageAspectRatio = 1.415;
  static const int _totalPages = 611;
  static const double _maxZoomScale = 3.0;

  @override
  void initState() {
    super.initState();
    _currentPageNotifier = ValueNotifier<int>(widget.initialPage + 1);
    _scrollController = ScrollController()..addListener(_onScroll);
    _zoomController = TransformationController()..addListener(_onZoomChanged);
    WidgetsBinding.instance.addObserver(this);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _persistLastRead(widget.initialPage + 1);
    });
  }

  // Toggles which widget owns single-finger drags: the page list (normal
  // reading, one finger scrolls between pages) or the zoom viewer (one
  // finger pans the zoomed-in view, like a photo gallery). Pinch with two
  // fingers always works to start/adjust the zoom either way.
  void _onZoomChanged() {
    final zoomed = _zoomController.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _isZoomed) {
      setState(() => _isZoomed = zoomed);
    }
  }

  // True whenever the page list must not scroll and the zoom viewer should
  // own the gesture instead: once actually zoomed in, or the instant a
  // second finger touches down. Freezing on pointer-down (rather than
  // waiting for a measurable pinch) means the list's own drag recognizer
  // never gets a chance to compete for either finger, so a two-finger drag
  // is recognized as a clean pinch regardless of its direction.
  bool get _zoomOwnsGesture => _isZoomed || _activePointers >= 2;

  void _onPointerDown(PointerDownEvent event) {
    setState(() => _activePointers++);
  }

  void _onPointerUp(PointerEvent event) {
    setState(() => _activePointers = (_activePointers - 1).clamp(0, 10));
  }

  // The reading screen is only ever *disposed* when the user pops it via the
  // in-app back arrow. Pressing the device Home button, switching apps, or
  // the OS killing the app in the background all leave this widget mounted
  // but merely paused — dispose() never runs for those. This observer is
  // what actually catches "the user left the reading screen" in every case,
  // so the last-read page gets flushed before the process can die.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _persistDebounce?.cancel();
      _persistLastRead(_currentPageNotifier.value);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final offset = _scrollController.offset;
    final delta = offset - _prevScrollOffset;

    if (delta > 8 && _isBarVisible) {
      setState(() => _isBarVisible = false);
    } else if (delta < -8 && !_isBarVisible) {
      setState(() => _isBarVisible = true);
    }
    _prevScrollOffset = offset;

    final screenWidth = MediaQuery.of(context).size.width;
    final itemHeight = screenWidth * _pageAspectRatio;

    int newPage = (offset / itemHeight).round() + 1;
    newPage = newPage.clamp(1, _totalPages);

    if (_currentPageNotifier.value != newPage) {
      _currentPageNotifier.value = newPage;
      _schedulePersistLastRead();
    }
  }

  // Coalesces rapid scroll updates into one write instead of one per scroll
  // tick — purely a write-volume optimization. Correctness no longer depends
  // on this timer firing: didChangeAppLifecycleState and dispose() both
  // flush the current page immediately, with no debounce, on every real exit
  // path.
  void _schedulePersistLastRead() {
    _persistDebounce?.cancel();
    _persistDebounce = Timer(const Duration(milliseconds: 400), () {
      _persistLastRead(_currentPageNotifier.value);
    });
  }

  void _persistLastRead(int page) {
    final isBangla = ref.read(languageProvider);
    final surahData = ref.read(surahMetadataProvider);
    ref
        .read(lastReadProvider.notifier)
        .updateCurrentPage(
          page,
          _getCurrentSurahName(page, surahData, isBangla),
        );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _persistDebounce?.cancel();
    _persistLastRead(_currentPageNotifier.value);
    _scrollController.dispose();
    _currentPageNotifier.dispose();
    _zoomController.removeListener(_onZoomChanged);
    _zoomController.dispose();
    super.dispose();
  }

  // --- UPDATED: Now supports Bengali names ---
  String _getCurrentSurahName(
    int currentPage,
    AsyncValue<List<dynamic>> surahData,
    bool isBangla,
  ) {
    return surahData.maybeWhen(
      data: (surahs) {
        String currentName = '';
        for (var surah in surahs) {
          if (surah.startPage <= currentPage) {
            currentName = isBangla ? surah.nameBn : surah.name;
          } else {
            break;
          }
        }
        final defaultTitle = isBangla ? 'হাফেজী আল-কুরআন' : 'Hafezi Quran';
        return currentName.isEmpty ? defaultTitle : currentName;
      },
      orElse: () => isBangla ? 'হাফেজী আল-কুরআন' : 'Hafezi Quran',
    );
  }

  void _jumpToPage(int pageNumber) {
    final itemHeight = MediaQuery.of(context).size.width * _pageAspectRatio;
    _scrollController.jumpTo((pageNumber - 1) * itemHeight);
  }

  // --- UPDATED: Bilingual Date Formatter ---
  String _getFormattedDate(bool isBangla) {
    final now = DateTime.now();

    if (isBangla) {
      final monthsBn = [
        'জানুয়ারি',
        'ফেব্রুয়ারি',
        'মার্চ',
        'এপ্রিল',
        'মে',
        'জুন',
        'জুলাই',
        'আগস্ট',
        'সেপ্টেম্বর',
        'অক্টোবর',
        'নভেম্বর',
        'ডিসেম্বর',
      ];
      return '${AppTexts.toBanglaNumber(now.day)} ${monthsBn[now.month - 1]}, ${AppTexts.toBanglaNumber(now.year)}';
    } else {
      final monthsEn = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${monthsEn[now.month - 1]} ${now.day}, ${now.year}';
    }
  }

  // --- UPDATED: Bilingual Bookmark Dialog ---
  void _showBookmarkDialog() {
    final isBangla = ref.read(languageProvider);
    final TextEditingController nameController = TextEditingController();

    final int currentPage = _currentPageNotifier.value;
    final String currentSurah = _getCurrentSurahName(
      currentPage,
      ref.read(surahMetadataProvider),
      isBangla,
    );

    // currentPage is the file number (page_N.webp); the cover page was left
    // out of the file set, so the page shown to the user is one higher.
    final int displayPage = currentPage + 1;
    final String pageNumStr = isBangla
        ? AppTexts.toBanglaNumber(displayPage)
        : displayPage.toString();
    final String subtitleText = isBangla
        ? 'সূরা: $currentSurah • পৃষ্ঠা $pageNumStr'
        : 'Surah: $currentSurah • Page $displayPage';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF8F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'বুকমার্ক যোগ করুন' : 'Add Bookmark',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitleText,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: isBangla
                      ? 'বুকমার্কের নাম লিখুন (যেমন: প্রতিদিনের লক্ষ্য)'
                      : 'Enter bookmark name (e.g., Daily Goal)',
                  hintStyle: const TextStyle(
                    color: Colors.black38,
                    fontSize: 14,
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF165d31)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                isBangla ? 'বাতিল' : 'Cancel',
                style: const TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  final newBookmark = Bookmark(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    surahName: currentSurah,
                    page: currentPage,
                    date: _getFormattedDate(isBangla),
                  );

                  ref.read(bookmarkProvider.notifier).addBookmark(newBookmark);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBangla
                            ? '"$name" বুকমার্কে সংরক্ষিত হয়েছে!'
                            : 'Saved "$name" to bookmarks!',
                      ),
                      backgroundColor: const Color(0xFF165d31),
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text(
                isBangla ? 'সংরক্ষণ করুন' : 'Save',
                style: const TextStyle(
                  color: Color(0xFF165d31),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- UPDATED: Bilingual Search Dialog ---
  void _showSearchDialog() {
    final isBangla = ref.read(languageProvider);
    final TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF8F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'পৃষ্ঠায় যান' : 'Go to Page',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: searchController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: isBangla
                  ? 'পৃষ্ঠা নম্বর দিন (২-৬১২)'
                  : 'Enter page (2-612)',
              hintStyle: const TextStyle(color: Colors.black38),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF165d31)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                isBangla ? 'বাতিল' : 'Cancel',
                style: const TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {
                // If they type Bangla numbers, we need to convert to English for parsing
                String inputText = searchController.text;
                if (isBangla) {
                  const bangla = [
                    '০',
                    '১',
                    '২',
                    '৩',
                    '৪',
                    '৫',
                    '৬',
                    '৭',
                    '৮',
                    '৯',
                  ];
                  const english = [
                    '0',
                    '1',
                    '2',
                    '3',
                    '4',
                    '5',
                    '6',
                    '7',
                    '8',
                    '9',
                  ];
                  for (int i = 0; i < 10; i++) {
                    inputText = inputText.replaceAll(bangla[i], english[i]);
                  }
                }

                int? page = int.tryParse(inputText);
                if (page != null) {
                  // Typed value is the displayed page (2-612); _jumpToPage
                  // expects a file number (1-611), one lower.
                  if (page < 2) page = 2;
                  if (page > _totalPages + 1) page = _totalPages + 1;

                  Navigator.pop(context);
                  _jumpToPage(page - 1);
                }
              },
              child: Text(
                isBangla ? 'যান' : 'Go',
                style: const TextStyle(
                  color: Color(0xFF165d31),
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
    final mq = MediaQuery.of(context);
    final screenWidth = mq.size.width;
    final statusBarHeight = mq.padding.top;
    final itemHeight = screenWidth * _pageAspectRatio;

    // Watch providers
    final isBangla = ref.watch(languageProvider);
    final surahData = ref.watch(surahMetadataProvider);

    if (!_didInitialScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_didInitialScroll && _scrollController.hasClients) {
          _scrollController.jumpTo(widget.initialPage * itemHeight);
          _didInitialScroll = true;
        }
      });
    }

    return PopScope(
      // Fires for every way this screen can be left — the in-app back
      // arrow's Navigator.pop(), the system back button, and the back
      // gesture all route through here identically, so the last-read page
      // gets flushed the same way regardless of which one was used.
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _persistDebounce?.cancel();
          _persistLastRead(_currentPageNotifier.value);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        body: Stack(
          children: [
            // The whole page list zooms as one continuous surface (like a
            // long webpage), rather than each page zooming independently.
            // At rest (not zoomed), pan/scale stay off so a single-finger
            // drag reaches the ListView underneath and scrolls between
            // pages normally; pinching with two fingers always works to
            // start a zoom. Once zoomed, the ListView's own scrolling is
            // frozen and the viewer takes over single-finger drags so you
            // can pan the magnified view in any direction, like a photo
            // gallery.
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: _onPointerDown,
                onPointerUp: _onPointerUp,
                onPointerCancel: _onPointerUp,
                child: InteractiveViewer(
                  transformationController: _zoomController,
                  minScale: 1.0,
                  maxScale: _maxZoomScale,
                  scaleEnabled: true,
                  panEnabled: _zoomOwnsGesture,
                  clipBehavior: Clip.hardEdge,
                  // The default Material scrollbar would otherwise draw its
                  // own grey track over our custom page-number thumb.
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: _zoomOwnsGesture
                          ? const NeverScrollableScrollPhysics()
                          : const ClampingScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _totalPages,
                      itemExtent: itemHeight,
                      itemBuilder: (context, index) {
                        final pageNumber = index + 1;
                        return Image.asset(
                          'assets/quran/page_$pageNumber.webp',
                          width: screenWidth,
                          height: itemHeight,
                          fit: BoxFit.fill,
                          gaplessPlayback: true,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Custom Vertical Fast-Scroll Slider. Only the thumb itself is
            // draggable — not the whole right-edge strip — so resting a
            // finger or swiping anywhere else near the edge (e.g. the
            // system back gesture) doesn't hijack the page position.
            Positioned(
              right: 4,
              top: 120,
              bottom: 40,
              width: 40,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, child) {
                      const double thumbHeight = 36;
                      final double trackHeight =
                          constraints.maxHeight - thumbHeight;
                      final double percentage =
                          (currentPage - 1) / (_totalPages - 1);
                      final double thumbY = percentage * trackHeight;
                      final int numbertoDisplay = currentPage + 1;
                      // Convert thumb text to Bangla if needed
                      final displayPageNum = isBangla
                          ? AppTexts.toBanglaNumber(numbertoDisplay)
                          : numbertoDisplay.toString();

                      // Positioned must sit directly inside a Stack, hence
                      // the wrapper here.
                      return Stack(
                        children: [
                          Positioned(
                            top: thumbY,
                            right: 0,
                            height: thumbHeight,
                            width: 40,
                            // A little extra invisible padding around the
                            // visual thumb makes it easier to grab without
                            // widening the strip that would otherwise catch
                            // stray touches.
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onVerticalDragUpdate: (details) {
                                if (trackHeight <= 0) return;
                                final double newThumbY =
                                    (thumbY + details.delta.dy).clamp(
                                      0.0,
                                      trackHeight,
                                    );
                                final double newPercentage =
                                    newThumbY / trackHeight;
                                final int targetPage =
                                    (newPercentage * (_totalPages - 1))
                                        .round() +
                                    1;
                                _jumpToPage(targetPage);
                              },
                              child: Center(
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF165d31,
                                    ).withOpacity(0.9),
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
                                    displayPageNum,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // Animated Top Bar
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
                      // Pass isBangla into the calculation
                      surahName: _getCurrentSurahName(
                        page,
                        surahData,
                        isBangla,
                      ),
                      semanticBack: isBangla ? 'পেছনে' : 'Back',
                      semanticBookmark: isBangla ? 'বুকমার্ক' : 'Bookmark',
                      semanticSearch: isBangla ? 'অনুসন্ধান' : 'Search',
                      onBack: () => Navigator.of(context).pop(),
                      onBookmark: _showBookmarkDialog,
                      onSearch: _showSearchDialog,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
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
  final String semanticBack;
  final String semanticBookmark;
  final String semanticSearch;
  final VoidCallback onBack;
  final VoidCallback onBookmark;
  final VoidCallback onSearch;

  const _TopBar({
    required this.statusBarHeight,
    required this.surahName,
    required this.semanticBack,
    required this.semanticBookmark,
    required this.semanticSearch,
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
                  semanticLabel: semanticBack,
                  onTap: onBack,
                ),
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
                  semanticLabel: semanticBookmark,
                  onTap: onBookmark,
                ),
                const SizedBox(width: 2),
                _TopBarButton(
                  icon: Icons.search_rounded,
                  semanticLabel: semanticSearch,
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
            child: Icon(icon, size: 22, color: const Color(0xFF165d31)),
          ),
        ),
      ),
    );
  }
}
