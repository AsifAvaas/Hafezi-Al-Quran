# Changelog

All notable changes to **Hafezi Al Quran** are documented in this file.

## [1.0.2] — 2026-12-16

### Changed
- **App Launcher & Store Icon:** Redesigned app icon (`#14372E` deep emerald background with high-contrast white calligraphy emblem) across Android adaptive, round, monochrome (Material You), iOS, web favicons, and Google Play Store `512×512` assets based on closed-testing feedback.
- **Theme-Synced Native Splash Screens:** Configured separate Light (`#FAF8F5`) and Dark (`#141414`) native splash screens with unclipped Android 12+ circular safe-zone framing, synchronized with the in-app theme toggle via Android `UiModeManager`.

---

## [1.0.1] — 2026-12-15

### Fixed
- Centered the 3-tab bottom navigation bar (`Home`, `Search`, `Bookmarks`) using equal `1/3`-width slots so the middle item remains aligned across both English and বাংলা labels.

---

## [1.0.0] — 2026-12-01

### Added
- **611-Page 15-Line Hafezi Mushaf:** High-clarity offline WebP Mushaf pages with live `Surah` and `Para • Page` orientation header and draggable fast-scroll page slider.
- **Continuous Multi-Page Zoom & Scroll:** Pinch and double-tap zoom (`1.0x`–`3.0x`) with seamless vertical scrolling, momentum inertia, and 2D horizontal panning across page boundaries.
- **Immersive Full-Screen Mode:** Single-tap page toggle (and scroll-down auto-hide) for both the top bar and page-number slider thumb.
- **Warm Night Reading (Dark Mode):** Custom parchment color-matrix filter (`#EDE6D6` ink on `#121614` charcoal) for comfortable low-light recitation.
- **Keep Screen Awake:** Persistent `wakelock_plus` integration (`ON` by default while reading) to prevent display sleep mid-page.
- **Fuzzy Surah & Para Search:** Phonetic and Damerau–Levenshtein typo-tolerant search across all 114 Surahs and 30 Paras in English, বাংলা, and Arabic, plus direct page jump (`2–612`).
- **Bilingual Interface (`English` / `বাংলা`):** Full UI translation including Bangla numerals, `SolaimanLipi` & `Uthmani` typography, and localized dates.
- **Bookmarks & Auto-Resume:** Named bookmarks with search, rename, and delete, plus automatic `Last Read` persistence on navigation and app lifecycle pauses.
- **Quick Settings & Offline Legal Docs:** Top-right settings sheet with Theme, Language, Keep Screen Awake, native Share App link (`asifakhuda.dev/quran`), About dialog, Privacy Policy, and Terms of Use.
