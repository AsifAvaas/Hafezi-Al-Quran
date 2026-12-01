import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/wakelock_provider.dart';
import '../translations.dart';

void showQuickSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const QuickSettingsSheet(),
  );
}

class QuickSettingsSheet extends ConsumerWidget {
  const QuickSettingsSheet({super.key});

  void _shareApp(bool isBangla) {
    final text = isBangla
        ? 'হাফেজী আল কুরআন — অফলাইন, বিজ্ঞাপনমুক্ত ১৫ লাইনের হাফেজী কুরআন অ্যাপ:\nhttps://www.asifakhuda.dev/quran'
        : 'Hafezi Al Quran — A clean, 100% offline, ad-free 15-line Hafezi Mushaf app:\nhttps://www.asifakhuda.dev/quran';
    SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _showLegalDocument(
    BuildContext context, {
    required String title,
    required String assetPath,
    required AppPalette palette,
  }) async {
    String raw = '';
    try {
      raw = await rootBundle.loadString(assetPath);
    } catch (_) {
      raw = 'Unable to load document.';
    }
    // Strip markdown '#' heading markers for clean plain-text presentation
    final cleaned = raw
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^#{1,3}\s*'), ''))
        .join('\n')
        .trim();

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
            fontSize: 18,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: SingleChildScrollView(
              child: Text(
                cleaned,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'OK',
              style: TextStyle(
                color: palette.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(
    BuildContext context, {
    required bool isBangla,
    required bool isDark,
    required AppPalette palette,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                isDark
                    ? 'assets/icon/Quran_App_Icon_Dark.png'
                    : 'assets/icon/Quran_App_Icon_Light.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppTexts.get('appTitle', isBangla),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    isBangla ? 'সংস্করণ ১.০.০' : 'Version 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isBangla
                  ? '১৫ লাইনের হাফেজী মুসহাফ — সম্পূর্ণ অফলাইন, বিজ্ঞাপনমুক্ত এবং মনোযোগসহ কুরআন তিলাওয়াত ও হিফজ মুরাজাআতের জন্য তৈরি।'
                  : '15-line Hafezi Mushaf — 100% offline, ad-free, and built for distraction-free Quran recitation and Hifz revision.',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showLegalDocument(
                      context,
                      title: AppTexts.get('privacyPolicy', isBangla),
                      assetPath: 'legal/PRIVACY_POLICY.md',
                      palette: palette,
                    );
                  },
                  icon: Icon(
                    Icons.privacy_tip_outlined,
                    size: 16,
                    color: palette.accent,
                  ),
                  label: Text(
                    AppTexts.get('privacyPolicy', isBangla),
                    style: TextStyle(color: palette.accent, fontSize: 13),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showLegalDocument(
                      context,
                      title: AppTexts.get('termsOfUse', isBangla),
                      assetPath: 'legal/TERMS_OF_USE.md',
                      palette: palette,
                    );
                  },
                  icon: Icon(
                    Icons.description_outlined,
                    size: 16,
                    color: palette.accent,
                  ),
                  label: Text(
                    AppTexts.get('termsOfUse', isBangla),
                    style: TextStyle(color: palette.accent, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              isBangla ? 'বন্ধ করুন' : 'Close',
              style: TextStyle(
                color: palette.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = ref.watch(languageProvider);
    final isDark = ref.watch(themeProvider);
    final keepAwake = ref.watch(wakelockProvider);
    final palette = AppPalette(isDark);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: palette.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.textMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.settings_outlined,
                    size: 20,
                    color: palette.accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppTexts.get('settings', isBangla),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Theme Row (Light / Dark)
              _SettingRow(
                label: AppTexts.get('themeLabel', isBangla),
                palette: palette,
                trailing: _SegmentedToggle(
                  palette: palette,
                  leftSelected: !isDark,
                  leftIcon: Icons.light_mode_rounded,
                  leftLabel: AppTexts.get('navLight', isBangla),
                  rightIcon: Icons.dark_mode_rounded,
                  rightLabel: AppTexts.get('navDark', isBangla),
                  onLeftTap: () {
                    if (isDark) {
                      ref.read(themeProvider.notifier).toggleTheme();
                    }
                  },
                  onRightTap: () {
                    if (!isDark) {
                      ref.read(themeProvider.notifier).toggleTheme();
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: palette.divider, height: 1),
              const SizedBox(height: 12),

              // Language Row (English / বাংলা)
              _SettingRow(
                label: AppTexts.get('languageLabel', isBangla),
                palette: palette,
                trailing: _SegmentedToggle(
                  palette: palette,
                  leftSelected: !isBangla,
                  leftLabel: 'English',
                  rightLabel: 'বাংলা',
                  onLeftTap: () {
                    if (isBangla) {
                      ref.read(languageProvider.notifier).toggleLanguage();
                    }
                  },
                  onRightTap: () {
                    if (!isBangla) {
                      ref.read(languageProvider.notifier).toggleLanguage();
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: palette.divider, height: 1),
              const SizedBox(height: 12),

              // Keep Screen Awake Row (On / Off)
              _SettingRow(
                label: AppTexts.get('keepAwakeLabel', isBangla),
                palette: palette,
                trailing: _SegmentedToggle(
                  palette: palette,
                  leftSelected: keepAwake,
                  leftIcon: Icons.visibility_outlined,
                  leftLabel: AppTexts.get('on', isBangla),
                  rightLabel: AppTexts.get('off', isBangla),
                  onLeftTap: () {
                    ref.read(wakelockProvider.notifier).setKeepAwake(true);
                  },
                  onRightTap: () {
                    ref.read(wakelockProvider.notifier).setKeepAwake(false);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: palette.divider, height: 1),
              const SizedBox(height: 8),

              // Quick Action Links: Share App • Privacy Policy • About
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ActionLinkButton(
                    icon: Icons.share_outlined,
                    label: AppTexts.get('shareApp', isBangla),
                    palette: palette,
                    onTap: () => _shareApp(isBangla),
                  ),
                  _ActionLinkButton(
                    icon: Icons.privacy_tip_outlined,
                    label: AppTexts.get('privacyPolicy', isBangla),
                    palette: palette,
                    onTap: () => _showLegalDocument(
                      context,
                      title: AppTexts.get('privacyPolicy', isBangla),
                      assetPath: 'legal/PRIVACY_POLICY.md',
                      palette: palette,
                    ),
                  ),
                  _ActionLinkButton(
                    icon: Icons.info_outline_rounded,
                    label: AppTexts.get('aboutApp', isBangla),
                    palette: palette,
                    onTap: () => _showAboutDialog(
                      context,
                      isBangla: isBangla,
                      isDark: isDark,
                      palette: palette,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionLinkButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppPalette palette;
  final VoidCallback onTap;

  const _ActionLinkButton({
    required this.icon,
    required this.label,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: palette.accent),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final AppPalette palette;
  final Widget trailing;

  const _SettingRow({
    required this.label,
    required this.palette,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  final AppPalette palette;
  final bool leftSelected;
  final IconData? leftIcon;
  final String leftLabel;
  final IconData? rightIcon;
  final String rightLabel;
  final VoidCallback onLeftTap;
  final VoidCallback onRightTap;

  const _SegmentedToggle({
    required this.palette,
    required this.leftSelected,
    this.leftIcon,
    required this.leftLabel,
    this.rightIcon,
    required this.rightLabel,
    required this.onLeftTap,
    required this.onRightTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.badgeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegmentChip(
            selected: leftSelected,
            icon: leftIcon,
            label: leftLabel,
            palette: palette,
            onTap: onLeftTap,
          ),
          _SegmentChip(
            selected: !leftSelected,
            icon: rightIcon,
            label: rightLabel,
            palette: palette,
            onTap: onRightTap,
          ),
        ],
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  final bool selected;
  final IconData? icon;
  final String label;
  final AppPalette palette;
  final VoidCallback onTap;

  const _SegmentChip({
    required this.selected,
    this.icon,
    required this.label,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? palette.heroCardBg : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : palette.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
