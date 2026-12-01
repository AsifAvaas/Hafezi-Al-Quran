# Version 1 Update — Roadmap for v1.1

This document compiles all planned features, UX enhancements, and technical notes for the **v1.1** update of **Hafezi Al Quran**, building on top of the completed **v1.0** release.

---

## Baseline Already Shipped in v1.0
- Continuous 611-page 15-line Hafezi Mushaf reader with multi-page zoom & 2D pan/momentum scrolling (`1x`–`3x`) and double-tap zoom.
- Single-tap immersive full-screen toggle (shows/hides both the top bar and fast-scroll page slider).
- Live `Surah Name` + `Para • Page` orientation header while reading.
- Fuzzy search across **Surahs** and **Paras** (English, Bangla, Arabic, phonetic spellings, typos) + direct page jump (`2–612`).
- Persistent **Light / Dark** theme (with warm-parchment night Mushaf filter) and **English / বাংলা** localization.
- Persistent **Keep Screen Awake** (`wakelock_plus`, ON by default while reading).
- Top-right **Quick Settings** sheet (`Theme`, `Language`, `Keep Screen Awake`, `Share App`, `Privacy Policy`, `Terms of Use`, `About`).
- Named **Bookmarks** with search, edit, and delete, plus automatic **Last Read** resume.

---

## Planned Features for v1.1

### 1. Horizontal RTL Page-Flip Reading Mode
- **Why:** Many Huffaz memorize and revise (*muraja'ah* / *daur*) using spatial memory of **right-hand (odd) vs. left-hand (even)** pages in the physical Imdadia 15-line Mushaf.
- **UX Design:**
  - Add a **Reading Mode** segmented switch inside `QuickSettingsSheet`: `Vertical Scroll` | `Page Flip`.
  - In `Page Flip` mode, render pages inside an RTL `PageView.builder(reverse: true)` so swiping left-to-right turns to the next Arabic page naturally, just like a physical Mushaf.
  - Preserve pinch-to-zoom, double-tap zoom, single-tap chrome toggle, and `Last Read` synchronization between both modes.
  - Optional subtle spine/margin indicator showing whether the current page is a right-side or left-side Mushaf page.

### 2. Sepia / Warm Paper Reading Theme
- **Why:** Offers a softer, low-blue-light daytime/evening reading surface between bright Light Mode (`#FAF8F5`) and Dark Mode (`#121614`).
- **UX Design:**
  - Expand the **Theme** selector in `QuickSettingsSheet` from 2 options to 3: `Light` | `Sepia` | `Dark`.
  - Apply a gentle warm-parchment `ColorFilter.matrix` on Mushaf pages (e.g., `#F4ECD8` paper with deep espresso `#231C14` ink) and matching sepia UI surfaces.

### 3. Khatam & Daily Hifz Revision (*Daur*) Tracker
- **Why:** Helps Huffaz and regular readers stay consistent during daily revision or Ramadan Khatam goals without cluttering the reading view.
- **UX Design:**
  - Optional compact progress bar or goal pill inside the Home screen's **Last Read** hero card (only shown when a user activates a goal).
  - Presets: *1 Para / day (30-day Khatam)*, *Half Para / day (60 days)*, or *Custom pages / day*.
  - Automatically tracks pages read locally in `SharedPreferences` (100% offline, zero account required).

### 4. Opt-In Local Reading Reminders (Offline Notifications)
- **Why:** Gentle, user-requested habit support without push servers, Firebase, or unsolicited alerts.
- **Core Rule:** Strictly **OFF by default**. Zero permission prompts on install—only request `POST_NOTIFICATIONS` if the user explicitly turns a reminder ON inside `QuickSettingsSheet`.
- **Planned Reminders (`flutter_local_notifications` + `timezone`):**
  1. **Daily Reading / Revision Reminder:** User selects a custom time (e.g., after Fajr or Maghrib). Tapping the notification opens directly to their **Last Read** page.
  2. **Friday Surah Al-Kahf Reminder:** Weekly local notification on Friday morning; tapping opens directly to **Surah Al-Kahf**.
  3. **Nightly Surah Al-Mulk Reminder:** Optional evening reminder; tapping opens directly to **Surah Al-Mulk**.

### 5. Ruku, Manzil & Sajdah Quick-Jump Index
- **Why:** Alongside Surah and Para tabs, Huffaz and regular reciters frequently look up **14 Sajdah Tilawat** locations or **7 Manzils** (weekly Khatam divisions).
- **UX Design:**
  - Add a compact **Sajdah / Manzil** quick-access filter or chip inside Search / Index to jump directly to any of the 14 Sajdah pages or 7 Manzil starting pages, plus a subtle Sajdah badge in the reader top bar when viewing a page containing an Ayah of Sajdah.

### 6. Bookmark Folders / Color Tags & Local Backup
- **Why:** Power users who track *Hifz mistakes / mutashabihat*, *Daily Wird*, and *Ramadan progress* separately benefit from categorizing bookmarks and not losing them when switching phones.
- **UX Design:**
  - Color tags or categories on bookmarks (e.g., *Revision*, *Memorizing*, *Favorite*).
  - Simple offline **Export / Import JSON** option in `QuickSettingsSheet` (using system file picker / Share sheet) to back up Bookmarks & Last Read progress when changing devices.

---

## Technical Checklist Before Releasing v1.1
- [ ] Keep default install permissions at **zero runtime prompts** on first launch.
- [ ] Test both `Vertical Scroll` and `Page Flip` modes under `1x`–`3x` zoom on physical Android devices (e.g., Galaxy A52).
- [ ] Update `legal/PRIVACY_POLICY.md` only if any new local storage keys or optional notification permissions are introduced (confirming all data still stays 100% on-device).
- [ ] Bump `version:` in `pubspec.yaml` from `1.0.0+1` to `1.1.0+2` before building the Play Store `.aab` / `.apk`.
