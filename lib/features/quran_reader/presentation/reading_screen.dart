import 'dart:async';
import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../index/providers/metadata_provider.dart';
import '../providers/last_read_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/language_provider.dart'; // Language state
import '../providers/theme_provider.dart';
import '../providers/wakelock_provider.dart';
import '../translations.dart'; // For number conversion
import 'search_dialog.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  final int initialPage;

  const ReadingScreen({super.key, required this.initialPage});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final ValueNotifier<int> _currentPageNotifier;
  late final Ticker _flingTicker;

  bool _isBarVisible = true;
  double _prevScrollOffset = 0.0;
  bool _didInitialScroll = false;
  Timer? _persistDebounce;

  LastReadNotifier? _cachedLastReadNotifier;
  bool _cachedIsBangla = false;
  AsyncValue<List<Surah>> _cachedSurahData = const AsyncValue.loading();
  bool? _appliedWakelock;

  double _scale = 1.0;
  double _baseScale = 1.0;
  double _panX = 0.0;
  Offset? _lastFocalPoint;
  Offset? _doubleTapPosition;
  int _activePointers = 0;

  Simulation? _flingSimX;
  Simulation? _flingSimY;

  static const double _pageAspectRatio = 1.415;
  static const int _totalPages = 611;
  static const double _maxZoomScale = 3.0;

  bool get _isZoomed => _scale > 1.01;
  bool get _customGestureActive => _isZoomed || _activePointers >= 2;

  @override
  void initState() {
    super.initState();
    _currentPageNotifier = ValueNotifier<int>(widget.initialPage + 1);
    _scrollController = ScrollController()..addListener(_onScroll);
    _flingTicker = createTicker(_onFlingTick);
    WidgetsBinding.instance.addObserver(this);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _persistLastRead(widget.initialPage + 1);
    });
  }

  void _stopFling() {
    if (_flingTicker.isActive) {
      _flingTicker.stop();
    }
    _flingSimX = null;
    _flingSimY = null;
  }

  void _onFlingTick(Duration elapsed) {
    if (!mounted) {
      _stopFling();
      return;
    }
    final double t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final mq = MediaQuery.of(context);
    final double screenWidth = mq.size.width;
    final double viewportHeight = mq.size.height;
    final double scaledItemHeight = screenWidth * _pageAspectRatio * _scale;
    final double minPanX = -(screenWidth * (_scale - 1.0));
    final double maxScroll = (_totalPages * scaledItemHeight - viewportHeight)
        .clamp(0.0, double.infinity);

    bool active = false;

    if (_flingSimX != null) {
      final double nextPanX = (-_flingSimX!.x(t)).clamp(minPanX, 0.0);
      if ((nextPanX - _panX).abs() > 0.1 && !_flingSimX!.isDone(t)) {
        active = true;
      }
      setState(() => _panX = nextPanX);
      if (nextPanX <= minPanX || nextPanX >= 0.0 || _flingSimX!.isDone(t)) {
        _flingSimX = null;
      }
    }

    if (_flingSimY != null && _scrollController.hasClients) {
      final double nextScroll = _flingSimY!.x(t).clamp(0.0, maxScroll);
      if ((nextScroll - _scrollController.offset).abs() > 0.1 &&
          !_flingSimY!.isDone(t)) {
        active = true;
      }
      _scrollController.jumpTo(nextScroll);
      if (nextScroll <= 0.0 ||
          nextScroll >= maxScroll ||
          _flingSimY!.isDone(t)) {
        _flingSimY = null;
      }
    }

    if (!active && _flingSimX == null && _flingSimY == null) {
      _stopFling();
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    _stopFling();
    _baseScale = _scale;
    _lastFocalPoint = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    // At 1x with a single finger, let ListView's native scroll physics own it.
    if (!_isZoomed && details.pointerCount < 2) {
      _lastFocalPoint = details.localFocalPoint;
      return;
    }

    final Offset currentFocal = details.localFocalPoint;
    final Offset prevFocal = _lastFocalPoint ?? currentFocal;
    _lastFocalPoint = currentFocal;

    final mq = MediaQuery.of(context);
    final double screenWidth = mq.size.width;
    final double viewportHeight = mq.size.height;
    final double baseItemHeight = screenWidth * _pageAspectRatio;

    final double oldScale = _scale;
    final double newScale = (_baseScale * details.scale).clamp(
      1.0,
      _maxZoomScale,
    );

    final double oldScroll = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    // Anchor the exact Mushaf point currently beneath the user's fingers.
    final double docX = (prevFocal.dx - _panX) / oldScale;
    final double docY = (oldScroll + prevFocal.dy) / oldScale;

    final double minPanX = -(screenWidth * (newScale - 1.0));
    final double newPanX = newScale <= 1.001
        ? 0.0
        : (currentFocal.dx - docX * newScale).clamp(minPanX, 0.0);

    final double maxScroll =
        (_totalPages * baseItemHeight * newScale - viewportHeight).clamp(
          0.0,
          double.infinity,
        );
    final double newScroll = (docY * newScale - currentFocal.dy).clamp(
      0.0,
      maxScroll,
    );

    final bool scaleChanged = (newScale - oldScale).abs() > 0.0005;

    setState(() {
      _scale = newScale <= 1.001 ? 1.0 : newScale;
      _panX = newPanX;
    });

    if (_scrollController.hasClients) {
      if (scaleChanged) {
        _prevScrollOffset = newScroll;
      }
      _scrollController.jumpTo(newScroll);
    }
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _lastFocalPoint = null;
    if (!_isZoomed) return;

    final Offset v = details.velocity.pixelsPerSecond;
    final double vx = v.dx;
    final double vy = -v.dy;

    if (vx.abs() > 50) {
      _flingSimX = ClampingScrollSimulation(position: -_panX, velocity: -vx);
    }
    if (vy.abs() > 50 && _scrollController.hasClients) {
      _flingSimY = ClampingScrollSimulation(
        position: _scrollController.offset,
        velocity: vy,
      );
    }

    if (_flingSimX != null || _flingSimY != null) {
      _flingTicker.start();
    }
  }

  void _onDoubleTap() {
    _stopFling();
    final mq = MediaQuery.of(context);
    final double screenWidth = mq.size.width;
    final double viewportHeight = mq.size.height;
    final double baseItemHeight = screenWidth * _pageAspectRatio;
    final Offset tapPos =
        _doubleTapPosition ?? Offset(screenWidth / 2, viewportHeight / 2);

    final double oldScale = _scale;
    final double newScale = _isZoomed ? 1.0 : 2.0;
    final double oldScroll = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    final double docX = (tapPos.dx - _panX) / oldScale;
    final double docY = (oldScroll + tapPos.dy) / oldScale;

    final double minPanX = -(screenWidth * (newScale - 1.0));
    final double newPanX = newScale <= 1.001
        ? 0.0
        : (tapPos.dx - docX * newScale).clamp(minPanX, 0.0);
    final double maxScroll =
        (_totalPages * baseItemHeight * newScale - viewportHeight).clamp(
          0.0,
          double.infinity,
        );
    final double newScroll = (docY * newScale - tapPos.dy).clamp(
      0.0,
      maxScroll,
    );

    setState(() {
      _scale = newScale;
      _panX = newPanX;
    });

    if (_scrollController.hasClients) {
      _prevScrollOffset = newScroll;
      _scrollController.jumpTo(newScroll);
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    _stopFling();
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
  void _syncWakelock(bool enable) {
    if (_appliedWakelock == enable) return;
    _appliedWakelock = enable;
    try {
      WakelockPlus.toggle(enable: enable);
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _persistDebounce?.cancel();
      _persistLastRead(_currentPageNotifier.value);
    } else if (_appliedWakelock == true) {
      try {
        WakelockPlus.enable();
      } catch (_) {}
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

    final mq = MediaQuery.of(context);
    final screenWidth = mq.size.width;
    final viewportHeight = mq.size.height;
    final scaledItemHeight = screenWidth * _pageAspectRatio * _scale;

    int newPage =
        ((offset + viewportHeight * 0.5) / scaledItemHeight).floor() + 1;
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
      if (mounted) {
        _persistLastRead(_currentPageNotifier.value);
      }
    });
  }

  void _persistLastRead(int page) {
    if (!mounted) return;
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
    try {
      WakelockPlus.disable();
    } catch (_) {}
    _stopFling();
    _flingTicker.dispose();
    final hadPendingWrite = _persistDebounce?.isActive ?? false;
    _persistDebounce?.cancel();

    final notifier = _cachedLastReadNotifier;
    if (hadPendingWrite && notifier != null) {
      final finalPage = _currentPageNotifier.value;
      final finalSurah = _getCurrentSurahName(
        finalPage,
        _cachedSurahData,
        _cachedIsBangla,
      );
      Future.microtask(() => notifier.updateCurrentPage(finalPage, finalSurah));
    }

    _scrollController.dispose();
    _currentPageNotifier.dispose();
    super.dispose();
  }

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
        final defaultTitle = isBangla ? 'হাফেজী আল কুরআন' : 'Hafezi Al Quran';
        return currentName.isEmpty ? defaultTitle : currentName;
      },
      orElse: () => isBangla ? 'হাফেজী আল কুরআন' : 'Hafezi Al Quran',
    );
  }

  String _getCurrentParaPageSubtitle(
    int currentPage,
    AsyncValue<List<Map<String, dynamic>>> paraData,
    bool isBangla,
  ) {
    int currentParaId = 1;
    paraData.whenData((paras) {
      for (final para in paras) {
        final startPage = para['start_page'] as int;
        if (startPage <= currentPage) {
          currentParaId = para['id'] as int;
        } else {
          break;
        }
      }
    });

    final int displayPage = currentPage + 1;
    if (isBangla) {
      final paraStr = AppTexts.toBanglaNumber(currentParaId);
      final pageStr = AppTexts.toBanglaNumber(displayPage);
      return 'পারা $paraStr • পৃষ্ঠা $pageStr';
    }
    return 'Para $currentParaId • Page $displayPage';
  }

  void _jumpToPage(int pageNumber) {
    _stopFling();
    final scaledItemHeight =
        MediaQuery.of(context).size.width * _pageAspectRatio * _scale;
    _scrollController.jumpTo((pageNumber - 1) * scaledItemHeight);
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
    final palette = AppPalette(ref.read(themeProvider));
    final TextEditingController nameController = TextEditingController();

    final int currentPage = _currentPageNotifier.value;
    final String currentSurah = _getCurrentSurahName(
      currentPage,
      ref.read(surahMetadataProvider),
      isBangla,
    );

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
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isBangla ? 'বুকমার্ক যোগ করুন' : 'Add Bookmark',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitleText,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                autofocus: true,
                style: TextStyle(color: palette.textPrimary),
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: isBangla
                      ? 'বুকমার্কের নাম লিখুন (যেমন: প্রতিদিনের লক্ষ্য)'
                      : 'Enter bookmark name (e.g., Daily Goal)',
                  hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.border),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.accent),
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
                style: TextStyle(color: palette.textSecondary),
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
                        style: const TextStyle(color: Colors.white),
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
                style: TextStyle(
                  color: palette.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          GlobalSearchDialog(onFilePageSelected: _jumpToPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenWidth = mq.size.width;
    final viewportHeight = mq.size.height;
    final statusBarHeight = mq.padding.top;
    final itemHeight = screenWidth * _pageAspectRatio;
    final scaledWidth = screenWidth * _scale;
    final scaledItemHeight = itemHeight * _scale;
    final effectivePanX = _isZoomed
        ? _panX.clamp(-(screenWidth * (_scale - 1.0)), 0.0)
        : 0.0;

    // Watch providers & cache values for safe access without `ref` in dispose()
    final isBangla = ref.watch(languageProvider);
    final isDark = ref.watch(themeProvider);
    final keepAwake = ref.watch(wakelockProvider);
    final palette = AppPalette(isDark);
    final surahData = ref.watch(surahMetadataProvider);
    final paraData = ref.watch(paraMetadataProvider);
    _cachedLastReadNotifier = ref.read(lastReadProvider.notifier);
    _cachedIsBangla = isBangla;
    _cachedSurahData = surahData;

    _syncWakelock(keepAwake);

    SystemChrome.setSystemUIOverlayStyle(
      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );

    if (!_didInitialScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_didInitialScroll && _scrollController.hasClients) {
          _scrollController.jumpTo(widget.initialPage * scaledItemHeight);
          _didInitialScroll = true;
        }
      });
    }

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _persistDebounce?.cancel();
          _persistLastRead(_currentPageNotifier.value);
        }
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: _onPointerDown,
                onPointerUp: _onPointerUp,
                onPointerCancel: _onPointerUp,
                onPointerSignal: (event) {
                  if (event is PointerScrollEvent &&
                      _isZoomed &&
                      _scrollController.hasClients) {
                    _stopFling();
                    final maxScroll =
                        (_totalPages * scaledItemHeight - viewportHeight).clamp(
                          0.0,
                          double.infinity,
                        );
                    final target =
                        (_scrollController.offset + event.scrollDelta.dy).clamp(
                          0.0,
                          maxScroll,
                        );
                    _scrollController.jumpTo(target);
                  }
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => setState(() => _isBarVisible = !_isBarVisible),
                  onDoubleTapDown: (d) => _doubleTapPosition = d.localPosition,
                  onDoubleTap: _onDoubleTap,
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onScaleEnd: _onScaleEnd,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: _customGestureActive
                          ? const NeverScrollableScrollPhysics()
                          : const ClampingScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _totalPages,
                      itemExtent: scaledItemHeight,
                      itemBuilder: (context, index) {
                        final pageNumber = index + 1;
                        Widget image = Image.asset(
                          'assets/quran/page_$pageNumber.webp',
                          width: scaledWidth,
                          height: scaledItemHeight,
                          fit: BoxFit.fill,
                          gaplessPlayback: true,
                        );
                        if (isDark) {
                          image = ColorFiltered(
                            colorFilter: AppPalette.mushafDarkFilter,
                            child: image,
                          );
                        }
                        if (!_isZoomed) return image;
                        return ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.topLeft,
                            minWidth: scaledWidth,
                            maxWidth: scaledWidth,
                            minHeight: scaledItemHeight,
                            maxHeight: scaledItemHeight,
                            child: Transform.translate(
                              offset: Offset(effectivePanX, 0),
                              child: image,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Custom Vertical Fast-Scroll Slider (auto-hides with Top Bar)
            Positioned(
              right: 4,
              top: 120,
              bottom: 40,
              width: 40,
              child: IgnorePointer(
                ignoring: !_isBarVisible,
                child: AnimatedSlide(
                  offset: _isBarVisible ? Offset.zero : const Offset(1.2, 0),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  child: AnimatedOpacity(
                    opacity: _isBarVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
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
                            final displayPageNum = isBangla
                                ? AppTexts.toBanglaNumber(numbertoDisplay)
                                : numbertoDisplay.toString();

                            return Stack(
                              children: [
                                Positioned(
                                  top: thumbY,
                                  right: 0,
                                  height: thumbHeight,
                                  width: 40,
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
                                          color: palette.heroCardBg.withValues(
                                            alpha: 0.92,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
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
                ),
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
                      isDark: isDark,
                      palette: palette,
                      surahName: _getCurrentSurahName(
                        page,
                        surahData,
                        isBangla,
                      ),
                      paraPageSubtitle: _getCurrentParaPageSubtitle(
                        page,
                        paraData,
                        isBangla,
                      ),
                      semanticBack: isBangla ? 'পেছনে' : 'Back',
                      semanticTheme: isBangla
                          ? (isDark ? 'লাইট মোড' : 'ডার্ক মোড')
                          : (isDark ? 'Light Mode' : 'Dark Mode'),
                      semanticBookmark: isBangla ? 'বুকমার্ক' : 'Bookmark',
                      semanticSearch: isBangla ? 'অনুসন্ধান' : 'Search',
                      onBack: () => Navigator.of(context).pop(),
                      onToggleTheme: () =>
                          ref.read(themeProvider.notifier).toggleTheme(),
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
  final bool isDark;
  final AppPalette palette;
  final String surahName;
  final String paraPageSubtitle;
  final String semanticBack;
  final String semanticTheme;
  final String semanticBookmark;
  final String semanticSearch;
  final VoidCallback onBack;
  final VoidCallback onToggleTheme;
  final VoidCallback onBookmark;
  final VoidCallback onSearch;

  const _TopBar({
    required this.statusBarHeight,
    required this.isDark,
    required this.palette,
    required this.surahName,
    required this.paraPageSubtitle,
    required this.semanticBack,
    required this.semanticTheme,
    required this.semanticBookmark,
    required this.semanticSearch,
    required this.onBack,
    required this.onToggleTheme,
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
          decoration: BoxDecoration(
            color: palette.topBarGlass,
            border: Border(
              bottom: BorderSide(color: palette.border, width: 0.8),
            ),
          ),
          child: SizedBox(
            height: 58,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _TopBarButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  semanticLabel: semanticBack,
                  color: palette.accent,
                  onTap: onBack,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        surahName,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        paraPageSubtitle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: palette.textSecondary,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                _TopBarButton(
                  icon: isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_outlined,
                  semanticLabel: semanticTheme,
                  color: palette.accent,
                  onTap: onToggleTheme,
                ),
                _TopBarButton(
                  icon: Icons.bookmark_border_rounded,
                  semanticLabel: semanticBookmark,
                  color: palette.accent,
                  onTap: onBookmark,
                ),
                _TopBarButton(
                  icon: Icons.search_rounded,
                  semanticLabel: semanticSearch,
                  color: palette.accent,
                  onTap: onSearch,
                ),
                const SizedBox(width: 4),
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
  final Color color;
  final VoidCallback onTap;

  const _TopBarButton({
    required this.icon,
    required this.semanticLabel,
    required this.color,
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
            width: 44,
            height: 44,
            child: Icon(icon, size: 21, color: color),
          ),
        ),
      ),
    );
  }
}
