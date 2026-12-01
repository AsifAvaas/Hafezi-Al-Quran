class AppTexts {
  // A helper function to convert English numbers to Bangla numerals
  static String toBanglaNumber(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bangla = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

    String text = number.toString();
    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(english[i], bangla[i]);
    }
    return text;
  }

  // A dictionary for all your static UI text
  static const Map<String, Map<bool, String>> strings = {
    // Top Bar & Tabs
    'appTitle': {false: 'Hafezi Al Quran', true: 'হাফেজী আল কুরআন'},
    'tabSurah': {false: 'SURAH', true: 'সূরা'},
    'tabPara': {false: 'PARA', true: 'পারা'},

    // Last Read Section
    'lastRead': {false: 'Last Read', true: 'সর্বশেষ পঠিত'},
    'startReading': {false: 'Start Reading', true: 'পড়া শুরু করুন'},
    'page': {false: 'Page', true: 'পৃষ্ঠা'},

    // Bottom Nav & Settings
    'navHome': {false: 'Home', true: 'হোম'},
    'navSearch': {false: 'Search', true: 'অনুসন্ধান'},
    'navBookmarks': {false: 'Bookmarks', true: 'বুকমার্ক'},
    'settings': {false: 'Settings', true: 'সেটিংস'},
    'themeLabel': {false: 'Theme', true: 'থিম'},
    'languageLabel': {false: 'Language', true: 'ভাষা'},
    'keepAwakeLabel': {
      false: 'Keep Screen Awake',
      true: 'স্ক্রিন সচল রাখুন',
    },
    'on': {false: 'On', true: 'চালু'},
    'off': {false: 'Off', true: 'বন্ধ'},
    'shareApp': {false: 'Share App', true: 'অ্যাপ শেয়ার করুন'},
    'privacyPolicy': {false: 'Privacy Policy', true: 'গোপনীয়তা নীতি'},
    'termsOfUse': {false: 'Terms of Use', true: 'ব্যবহারের শর্তাবলী'},
    'aboutApp': {false: 'About', true: 'অ্যাপ সম্পর্কে'},
    'paraWord': {false: 'Para', true: 'পারা'},
    'navDark': {false: 'Dark', true: 'ডার্ক'},
    'navLight': {false: 'Light', true: 'লাইট'},
    'filterSurahPara': {
      false: 'Filter Surah or Para...',
      true: 'সূরা বা পারা খুঁজুন...',
    },

    // Search Dialog
    'goToPage': {false: 'Go to Page', true: 'পৃষ্ঠায় যান'},
    'enterPage': {
      false: 'Enter page (1-611)',
      true: 'পৃষ্ঠা নম্বর দিন (১-৬১১)',
    },
    'cancel': {false: 'Cancel', true: 'বাতিল'},
    'go': {false: 'Go', true: 'যান'},

    // Bookmark Screen
    'bookmarksTitle': {false: 'Bookmarks', true: 'বুকমার্কসমূহ'},
    'noBookmarks': {false: 'No bookmarks yet.', true: 'কোনো বুকমার্ক নেই।'},
    'tapToSave': {
      false: 'Tap the bookmark icon while\nreading to save a page!',
      true: 'পড়ার সময় পৃষ্ঠাটি সেভ করতে\nবুকমার্ক আইকনে ট্যাপ করুন!',
    },
    'saved': {false: 'Saved:', true: 'সংরক্ষিত:'},
  };

  // Helper to grab the correct string
  static String get(String key, bool isBangla) {
    return strings[key]?[isBangla] ?? key;
  }
}
