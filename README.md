# Hafezi Al-Quran — Distraction-Free Quran Reader

A clean, minimalist, offline-first Quran application built with Flutter. It reproduces the standard 15-line Madinah Mushaf page-by-page, using pre-rendered page images, with English and Bangla UI support.

## Philosophy

The goal of this app is a seamless, completely ad-free reading experience: no distracting UI elements, no required internet connection, no paywalls. Just the Quran, rendered exactly as printed, with the few tools a reader actually needs — bookmarks, search, and automatic resume.

## Features

- **Authentic Mushaf Pages** — All 611 pages of the Madinah Mushaf are bundled as image assets (`assets/images/quran_pages/page_N.webp`) and rendered in a vertical, continuously scrollable `ListView`, so page layout and line breaks match the printed copy exactly.
- **Offline First** — All images, fonts, and data (Surah/Para metadata) ship inside the app bundle. No network access is used anywhere.
- **Surah & Para Index** — Home screen with two tabs: browse by Surah (chapter) or by Para/Juz, each row showing the Arabic name, translated name, type (Makkah/Madinah), and ayah count.
- **Persistent Reading State** — The app saves the last page read (and its Surah) to local storage and resumes there automatically, including a "Last Read" hero card on the home screen.
- **Bookmarks** — Save named bookmarks from any page while reading; a dedicated Bookmarks tab lets you search, edit, or delete them, with add/edit/delete confirmation dialogs.
- **Search / Go to Page** — Two entry points: a quick "Go to Page" dialog on the reading screen, and a global search dialog (from the bottom nav) that matches Surah names (English or Bangla) or jumps straight to a page number.
- **Fast-Scroll Slider** — A draggable vertical slider on the right edge of the reading screen for quickly jumping across all 611 pages, with a live page-number thumb.
- **Distraction-Free Reading UI** — The top bar (back / bookmark / search) auto-hides on scroll-down and reappears on scroll-up, maximizing screen space for the page image.
- **Bilingual UI (English / Bangla)** — A language toggle in the bottom nav switches all UI chrome, Surah/Para names, dates, and numerals (Bangla numeral conversion included) between English and Bangla, using the bundled `SolaimanLipi` Bangla font.

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.11.1`)
- **State Management:** Riverpod 3 (`flutter_riverpod`), using the modern `Notifier` / `NotifierProvider` and `FutureProvider` APIs
- **Local Storage:** `shared_preferences` — stores last-read page/Surah, bookmarks (as JSON), and language preference
- **Data Source:** Bundled JSON metadata (`assets/data/metadata.json` for Surahs, `assets/data/para_metadata.json` for Para/Juz) plus per-page `.webp` Mushaf images
- **Typography:** `Uthmani` (KFGQPC-style Arabic font, `assets/fonts/hafs-smart.ttf`) for Arabic Surah names, and `BanglaFont` (`SolaimanLipi.ttf`) for Bangla UI text

> Note: `lib/features/quran_reader/providers/quran_provider.dart` still loads a line-by-line `pages.json` dataset from an earlier text-rendering approach. The reading screen no longer uses it — pages are now rendered as images — so this provider is currently dead code kept from a prior iteration.

## Project Structure

```
lib/
|-- main.dart                          # App entry point, ProviderScope, MaterialApp/theme setup
|-- features/
|   |-- index/
|   |   |-- presentation/
|   |   |   `-- index_screen.dart      # Home screen: Last Read card, Surah/Para tabs
|   |   `-- providers/
|   |       `-- metadata_provider.dart # Surah & Para metadata models + FutureProviders
|   `-- quran_reader/
|       |-- presentation/
|       |   |-- reading_screen.dart    # Core page-image ListView, top bar, fast-scroll slider
|       |   |-- bookmark_screen.dart   # Bookmarks list, search, edit/delete
|       |   |-- search_dialog.dart     # Global search (Surah name or page number)
|       |   `-- custom_bottom_nav.dart # Bottom navigation bar (Home/Search/Bookmarks/Language)
|       |-- providers/
|       |   |-- last_read_provider.dart  # Persists & exposes last-read page/Surah
|       |   |-- bookmark_provider.dart   # Bookmark CRUD backed by shared_preferences
|       |   |-- language_provider.dart   # English/Bangla toggle, persisted
|       |   `-- quran_provider.dart      # Legacy line-by-line page loader (unused)
|       `-- translations.dart          # Static EN/BN string dictionary + Bangla numeral helper

assets/
|-- data/
|   |-- metadata.json          # Surah list: id, name, arabic, name_bn, type, ayahs, start_page
|   |-- para_metadata.json     # Para/Juz list: id, name, name_bn, start_page
|   `-- pages.json             # Legacy line-by-line page text (unused by current reader)
|-- fonts/
|   |-- hafs-smart.ttf         # Uthmani Arabic font
|   `-- SolaimanLipi.ttf       # Bangla font
`-- images/quran_pages/
    `-- page_0.webp ... page_611.webp   # Rendered Mushaf page images
```

## Getting Started

### Prerequisites

- Flutter SDK matching the `^3.11.1` Dart constraint (install via [flutter.dev](https://flutter.dev/docs/get-started/install))
- Android Studio or Xcode (for platform SDKs/emulators), or VS Code with the Flutter & Dart extensions
- An Android emulator/device, or an iOS simulator/device (macOS required for iOS)

Verify your setup with:

```bash
flutter doctor
```

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd hafezi_al_quran
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Confirm the bundled assets are present (they are already checked into the repo):
   - `assets/data/metadata.json`, `assets/data/para_metadata.json`
   - `assets/images/quran_pages/page_0.webp` through `page_611.webp`
   - `assets/fonts/hafs-smart.ttf`, `assets/fonts/SolaimanLipi.ttf`
   All of these are already declared in `pubspec.yaml` under `flutter: assets:` and `flutter: fonts:`, so no extra configuration is needed.
4. Run the app:
   ```bash
   flutter run
   ```
   To target a specific device, list connected devices first with `flutter devices`, then run `flutter run -d <device-id>`.

### Building a release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (requires macOS + Xcode, and a configured signing team)
flutter build ios --release
```

The Android application ID is currently `com.example.hafezi_al_quran` (see `android/app/build.gradle.kts`) — update this before any real release/store submission.

### Running tests

```bash
flutter test
```

## Data Model Notes

- **Surah metadata** (`metadata.json`): each entry has `id`, `name` (English), `arabic`, `name_bn` (Bangla), `type` (`Makkah`/`Madinah`), `ayahs`, and `start_page` — the app derives which Surah is "current" while reading by finding the last Surah whose `start_page` is ≤ the visible page.
- **Para metadata** (`para_metadata.json`): plain maps with `id`, `name`, `name_bn`, `start_page`, consumed directly (no dedicated model class).
- **Bookmarks**: stored as a JSON-encoded list under the `quran_bookmarks` key in `shared_preferences`; each bookmark has `id` (timestamp-based), `name`, `surahName`, `page`, and a formatted `date`.
- **Last read**: stored under `last_read_page` and `last_read_surah` keys in `shared_preferences`.
- **Language**: stored as a bool under the `isBangla` key in `shared_preferences`.
- Page numbering: the reader supports pages 1–611; navigation callers commonly pass `startPage - 1` as `initialPage` since `ReadingScreen.initialPage` is 0-indexed against the `ListView`.

## Roadmap

- **Word-by-Word Analysis** — Tap a word to see its translation and grammar.
- **Audio Recitation** — Offline and/or streaming playback by reciter.
- **Translations** — Full English/Bangla ayah-by-ayah translation view, beyond the current UI-chrome-only bilingual support.
- **Hadith Library** — Verified Hadith collections for cross-referencing.
- **Dark Mode** — OLED-black theme with high-contrast text, as an alternative to the current light `#FAF8F5` theme.
- **App branding** — Custom app icon/logo and a non-`com.example` application ID (see `todo.txt`).

Built with focus and sincerity.
