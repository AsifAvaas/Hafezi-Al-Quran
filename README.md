<div align="center">

<img src="store_assets/play_store/feature_graphic_1024x500.png" alt="Hafezi Al Quran Banner" width="100%" />

<br />

<img src="store_assets/shaped_icons/app_logo_circle_1024.png" alt="Hafezi Al Quran Logo" width="84" />

# Hafezi Al Quran

**Distraction-Free 15-Line Hafezi Mushaf & Hifz Companion**  
*100% Offline • Zero Ads • Zero Tracking • Continuous Multi-Page Zoom • Warm Dark Mode • English & বাংলা*

[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-14372E?style=flat-square&logo=android&logoColor=white)](https://www.asifakhuda.dev/quran)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod%203-4CAF73?style=flat-square)](https://riverpod.dev)
[![Offline](https://img.shields.io/badge/Privacy-100%25%20Offline%20%26%20Ad--Free-165D31?style=flat-square)](#privacy--permissions)
[![Version](https://img.shields.io/badge/Release-v1.0.2-D4AF37?style=flat-square)](CHANGELOG.md)

[**Official Website**](https://www.asifakhuda.dev/quran) • [**Releases / APK**](https://github.com/AsifAvaas/Hafezi-Al-Quran/releases) • [**Changelog**](CHANGELOG.md) • [**v1.1 Roadmap**](docs/ROADMAP.md) • [**Privacy Policy**](https://www.asifakhuda.dev/quran/privacy)

</div>

---

## Overview

**Hafezi Al Quran** is a minimalist, offline-first Quran reader built with Flutter that faithfully reproduces the traditional **15-line Hafezi Mushaf** across all **611 pages**. Designed specifically for uninterrupted daily recitation (*tilawat*) and Hifz revision (*muraja'ah* / *daur*), it ships with zero advertisements, zero tracking, zero network permissions, and seamless **English** & **বাংলা (Bangla)** localization.

---

## App Preview

### Reading & Bilingual Experience

<div align="center">
<table>
  <tr>
    <td align="center" width="25%">
      <img src="assets/images/8.png" alt="Home Screen in English" width="210" /><br />
      <sub><b>Home (English)</b><br />Last Read & Surah Index</sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/images/1.png" alt="Home Screen in Bangla" width="210" /><br />
      <sub><b>Home (বাংলা)</b><br />Full Bangla UI & Numerals</sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/images/5.png" alt="Mushaf Reader Light Mode" width="210" /><br />
      <sub><b>15-Line Mushaf (Light)</b><br />Surah, Para & Page Header</sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/images/6.png" alt="Mushaf Reader Dark Mode" width="210" /><br />
      <sub><b>Night Mushaf (Dark Mode)</b><br />Warm Parchment Calligraphy</sub>
    </td>
  </tr>
</table>
</div>

### Search, Bookmarks & Quick Settings

<div align="center">
<table>
  <tr>
    <td align="center" width="33%">
      <img src="assets/images/4.png" alt="Fuzzy Surah and Para Search" width="220" /><br />
      <sub><b>Fuzzy Search</b><br />Surah, Para & Page Jump (2–612)</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/images/7.png" alt="Saved Bookmarks Screen" width="220" /><br />
      <sub><b>Named Bookmarks</b><br />Search, Edit & Quick Jump</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/images/2.png" alt="Quick Settings Bottom Sheet" width="220" /><br />
      <sub><b>Quick Settings</b><br />Theme, Language & Screen Awake</sub>
    </td>
  </tr>
</table>
</div>

---

## Key Features

| Feature | Description |
| :--- | :--- |
| **Authentic 15-Line Mushaf** | All 611 high-clarity WebP Mushaf pages bundled offline (`assets/quran/page_1.webp` – `page_611.webp`), preserving exact printed line breaks and page endings relied upon by Huffaz. |
| **Continuous Multi-Page Zoom** | Pinch or double-tap to zoom up to `3.0x` while scrolling smoothly up and down across page boundaries with native momentum inertia and 2D horizontal panning. |
| **Immersive Full-Screen Mode** | Single-tap anywhere on a page (or scroll downward) to smoothly hide both the top bar and the right-edge fast-scroll page slider for distraction-free reading. |
| **Warm Night Reading (Dark Mode)** | Custom color-matrix night filter renders warm parchment calligraphy (`#EDE6D6`) over a deep charcoal surface (`#121614`), with Android 12+ theme-synced native splash screens. |
| **Keep Screen Awake** | Built-in wakelock (`ON` by default while reading) prevents the phone display from dimming or locking mid-recitation. |
| **Fuzzy Surah & Para Search** | Typo- and transliteration-tolerant search across all **114 Surahs** and **30 Paras** in English, বাংলা, and Arabic (e.g., `yaseen`, `bakara`, `sayakul`, `para 30`), plus instant page jump (`2–612`). |
| **Bilingual UI (`EN` / `বাংলা`)** | Instant switching between English and Bangla across headers, Surah/Para lists, bookmarks, dialogs, dates, and numerals (`SolaimanLipi` + `Uthmani` fonts). |
| **Auto-Resume & Bookmarks** | Automatically flushes your exact last-read page on back navigation or app backgrounding, alongside unlimited named bookmarks with search, rename, and delete. |

---

## Brand Palette

| Role | Light Mode | Dark Mode |
| :--- | :--- | :--- |
| **App & Mushaf Background** | `#FAF8F5` `rgb(250, 248, 245)` | `#121614` `rgb(18, 22, 20)` |
| **Elevated Surface / Sheet** | `#EBE4D8` / `#FFFFFF` | `#1B211E` `rgb(27, 33, 30)` |
| **Primary Brand & App Icon** | `#165D31` / `#14372E` *(Deep Emerald)* | `#4CAF73` *(Sage Emerald)* |
| **Mushaf Calligraphy Ink** | `#000000` *(Crisp Black)* | `#EDE6D6` *(Warm Parchment)* |

---

## Tech Stack & Project Structure

- **Framework:** Flutter (Dart SDK `^3.11.1`)
- **State Management:** Riverpod 3 (`flutter_riverpod` `Notifier` & `FutureProvider`)
- **Persistence:** `shared_preferences` (local on-device JSON & preference storage)
- **Device Utilities:** `wakelock_plus` (keep screen awake), `share_plus` (native OS share sheet)
- **Icons & Splash:** Adaptive, Round, and Android 13+ Material You `<monochrome>` icons + theme-synced Light/Dark native splash screens

```text
Hafezi-Al-Quran/
├── .github/ISSUE_TEMPLATE/                             # Bug report & feature request templates
├── lib/
│   ├── main.dart                                       # App entry point, Light/Dark ThemeData
│   └── features/
│       ├── index/
│       │   ├── presentation/index_screen.dart          # Home screen: Last Read card, Surah & Para tabs
│       │   └── providers/metadata_provider.dart        # Surah & Para JSON models + providers
│       └── quran_reader/
│           ├── presentation/
│           │   ├── reading_screen.dart                 # Multi-page zoom/scroll reader, slider & top bar
│           │   ├── search_dialog.dart                  # Fuzzy Surah, Para & Page search dialog
│           │   ├── bookmark_screen.dart                # Bookmark list, fuzzy filter, edit/delete
│           │   ├── quick_settings_sheet.dart           # Theme, Language, Wakelock, Share & Legal sheet
│           │   └── custom_bottom_nav.dart              # Centered 3-tab bottom navigation bar
│           ├── providers/
│           │   ├── last_read_provider.dart             # Ordered FIFO persistence for Last Read page
│           │   ├── bookmark_provider.dart              # Bookmark CRUD in SharedPreferences
│           │   ├── language_provider.dart              # English / বাংলা state
│           │   ├── theme_provider.dart                 # Light / Dark state, AppPalette & Mushaf filter
│           │   └── wakelock_provider.dart              # Keep Screen Awake preference
│           ├── utils/fuzzy_search.dart                 # Phonetic + Damerau-Levenshtein search scorer
│           └── translations.dart                       # Bilingual UI dictionary & Bangla numeral helper
├── assets/
│   ├── data/                                           # metadata.json (114 Surahs) & para_metadata.json (30 Paras)
│   ├── fonts/                                          # hafs-smart.ttf (Uthmani) & SolaimanLipi.ttf (Bangla)
│   ├── icon/                                           # App launcher & Light/Dark header emblems
│   ├── images/                                         # Live app screenshots for documentation
│   └── quran/                                          # 611 high-resolution WebP Mushaf pages
├── docs/                                               # ROADMAP.md (v1.1) & reference Mushaf source PDF
├── legal/                                              # Bundled PRIVACY_POLICY.md & TERMS_OF_USE.md
├── store_assets/                                       # Play Store graphics, transparent logos & favicons
├── test/                                               # Unit tests (FuzzySearch transliteration & typo suite)
├── tool/                                               # Metadata generation utility script
└── CHANGELOG.md                                        # Release history
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.11.1`)
- Android Studio / Android SDK (or Xcode on macOS for iOS builds)

### Run Locally
```bash
git clone https://github.com/AsifAvaas/Hafezi-Al-Quran.git
cd Hafezi-Al-Quran
flutter pub get
flutter run
```

### Run Static Analysis & Unit Tests
```bash
flutter analyze
flutter test
```

### Build Release Artifacts
```bash
# Signed Android APK (for direct installation / GitHub Releases)
flutter build apk --release

# Signed Android App Bundle (for Google Play Console)
flutter build appbundle --release
```

---

## Privacy & Permissions

**Hafezi Al Quran** collects **zero personal data**:
- **No Internet Permission** — The app cannot transmit anything off your device.
- **No Analytics, Crash Trackers, or Ads** — Zero third-party tracking SDKs.
- **100% Local Storage** — Your last-read page, bookmarks, language, theme, and screen-awake preference live strictly in local device storage and are deleted upon uninstalling the app.

Read the full [Privacy Policy](https://www.asifakhuda.dev/quran/privacy) and [Terms of Use](legal/TERMS_OF_USE.md).

---

## Roadmap (`v1.1`)

Planned enhancements documented in [docs/ROADMAP.md](docs/ROADMAP.md):
- Horizontal RTL **Page-Flip** reading mode alongside continuous vertical scroll
- **Sepia** warm-paper daytime reading theme
- Offline **Khatam & Daily Hifz (*Daur*)** progress tracker
- Strictly opt-in local reminders (Daily Wird, Friday *Surah Al-Kahf*, Nightly *Surah Al-Mulk*)
- **Sajdah & Manzil** quick-jump index and bookmark categories + JSON backup

---

<div align="center">

Built with focus and sincerity by [**Asif A Khuda**](https://www.asifakhuda.dev)  
[**asifakhuda.dev/quran**](https://www.asifakhuda.dev/quran)

</div>
