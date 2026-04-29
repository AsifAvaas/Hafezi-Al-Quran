# hafezi_al_quran - Distraction-Free Quran App

A clean, minimalist, offline-first Quran application built with Flutter. Designed to replicate the exact 15-line Madinah Mushaf layout using scalable text, eliminating the need for large high-definition image bundles.

## Philosophy

The primary goal of this application is to provide a seamless, completely ad-free reading experience. There are no distracting UI elements, no required internet connections, and no paywalls. Just the Holy Quran in its purest digital form.

## Architecture & Tech Stack

- **Framework:** Flutter (Mobile - iOS & Android)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Storage:** `shared_preferences` (for bookmarks and last-read state)
- **Data Source:** Local JSON dataset (line-by-line format mapped to the 604 pages of the Madinah Mushaf)
- **Typography:** Official KFGQPC Uthmanic Script (Hafs)

## Features (Version 1)

The initial release focuses purely on the reading experience and UI minimalism.

- **Perfect 15-Line Layout:** Achieved using dynamic FittedBox scaling, ensuring each line matches the physical Mushaf exactly across all screen sizes.
- **Offline First:** All text data and fonts are bundled directly in the app assets. No loading screens or internet connection required.
- **Intuitive Indexing:** Navigate effortlessly via Surah (Chapter) or Juz (Para).
- **Persistent Reading State:** Automatically saves the last page read so you can pick up exactly where you left off.
- **Distraction-Free UI:** Hides system navigation and app bars while reading to maximize screen real estate.

## Roadmap (Version 2)

Future updates will introduce deeper study tools while maintaining the minimalist ethos.

- **Translations:** English and Bengali translations integrated seamlessly.
- **Audio Recitation:** Offline and streaming options for top reciters.
- **Word-by-Word Analysis:** Tap a word to see its translation and grammar rules.
- **Hadith Library:** Access to verified Hadith collections for cross-referencing.
- **Dark Mode:** True OLED black backgrounds with highly readable `#EAEAEA` text.

## Getting Started

### Prerequisites

- Flutter SDK (latest stable release)
- VS Code with Flutter & Dart extensions
- Android Emulator (Pixel 7/8 recommended) or iOS Simulator

### Installation

1. Clone the repository: `git clone <repository-url>`
2. Install dependencies: `flutter pub get`
3. Ensure the official KFGQPC font (`hafs-smart.ttf`) is located in `assets/fonts/` and registered in `pubspec.yaml`.
4. Ensure the `pages.json` dataset is located in `assets/data/`.
5. Run the application: `flutter run`

## Project Structure (Feature-First)

The app utilizes a feature-driven architecture for maintainability and clean separation of business logic via Riverpod.

```
lib/
|-- core/      # App-wide constants, themes, and utilities
|-- data/      # JSON parsing, local storage repositories
|-- features/
|   |-- index/     # Surah and Juz navigation UI and state
|   |-- reading/   # Core 15-line PageView and typography logic
|   |-- settings/  # Bookmarks, themes, and user preferences
|-- main.dart  # Application entry point and Riverpod ProviderScope
```

Built with focus and sincerity.
