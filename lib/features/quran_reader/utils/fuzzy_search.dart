import 'dart:math' as math;
import '../../index/providers/metadata_provider.dart';

class ScoredSearchItem {
  final bool isPara;
  final Surah? surah;
  final Map<String, dynamic>? para;
  final double score;

  const ScoredSearchItem.surah(this.surah, this.score)
      : isPara = false,
        para = null;

  const ScoredSearchItem.para(this.para, this.score)
      : isPara = true,
        surah = null;

  int get startPage => isPara ? (para!['start_page'] as int) : surah!.startPage;
}

class FuzzySearch {
  static String toEnglishDigits(String input) {
    const bangla = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    String text = input;
    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(bangla[i], english[i]);
    }
    return text;
  }

  /// Basic normalization: lowercase, convert digits, remove punctuation.
  static String _normalize(String s) {
    return toEnglishDigits(s)
        .toLowerCase()
        .replaceAll(RegExp(r"[-''`._,()]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _compact(String s) => _normalize(s).replaceAll(' ', '');

  /// Strips leading Arabic article prefixes ("al", "ash", "ar", "an", etc.)
  static String _stripArticle(String compact) {
    final prefixes = [
      'al',
      'ash',
      'as',
      'ar',
      'an',
      'at',
      'ad',
      'az',
      'adh',
      'আল',
      'আস',
      'আর',
      'আন',
      'আত',
      'আয',
      'আদ',
      'আশ',
    ];
    for (final p in prefixes) {
      if (compact.length > p.length + 2 && compact.startsWith(p)) {
        return compact.substring(p.length);
      }
    }
    return compact;
  }

  /// Phonetic normalization for common English & Bangla Quran transliterations
  /// (e.g. "yaseen" == "yasin", "bakara" == "baqarah", "sayakul" == "sayaqool").
  static String _phonetic(String input) {
    String s = _compact(input);
    if (s.isEmpty) return s;

    // English transliteration equivalences
    s = s
        .replaceAll('ee', 'i')
        .replaceAll('oo', 'u')
        .replaceAll('ou', 'u')
        .replaceAll('aa', 'a')
        .replaceAll('ii', 'i')
        .replaceAll('uu', 'u')
        .replaceAll('ph', 'f')
        .replaceAll('kh', 'k')
        .replaceAll('gh', 'g')
        .replaceAll('sh', 's')
        .replaceAll('dh', 'z')
        .replaceAll('th', 'z')
        .replaceAll('q', 'k')
        .replaceAll('j', 'z')
        .replaceAll('w', 'v')
        .replaceAll('v', 'w')
        .replaceAll('y', 'i');

    // Bangla phonetic equivalences
    s = s
        .replaceAll('ী', 'ি')
        .replaceAll('ূ', 'ু')
        .replaceAll('ক্ব', 'ক')
        .replaceAll('য', 'জ')
        .replaceAll('ষ', 'স')
        .replaceAll('শ', 'স')
        .replaceAll('ণ', 'ন')
        .replaceAll('য়', 'য়')
        .replaceAll('ঊ', 'উ')
        .replaceAll('ঈ', 'ই');

    // Collapse consecutive duplicate characters ("rusull" -> "rusul")
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i == 0 || s[i] != s[i - 1]) {
        buf.write(s[i]);
      }
    }
    String collapsed = buf.toString();

    // Trim optional trailing silent 'h' in Latin transliterations ("baqarah" -> "baqara")
    if (collapsed.length > 3 && collapsed.endsWith('h')) {
      collapsed = collapsed.substring(0, collapsed.length - 1);
    }
    return collapsed;
  }

  /// Optimal String Alignment (Damerau-Levenshtein) distance so adjacent
  /// character swaps like "fathia" -> "fatiha" cost 1 edit instead of 2.
  static int _damerauLevenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final m = a.length;
    final n = b.length;
    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));

    for (int i = 0; i <= m; i++) {
      dp[i][0] = i;
    }
    for (int j = 0; j <= n; j++) {
      dp[0][j] = j;
    }

    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        int val = math.min(
          math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
          dp[i - 1][j - 1] + cost,
        );
        if (i > 1 &&
            j > 1 &&
            a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1)) {
          val = math.min(val, dp[i - 2][j - 2] + 1);
        }
        dp[i][j] = val;
      }
    }
    return dp[m][n];
  }

  /// Checks if all characters of [q] appear in order inside [target], returning
  /// a tightness score in [0..1] or 0 if not a subsequence.
  static double _subsequenceRatio(String q, String target) {
    if (q.isEmpty || target.isEmpty || q.length > target.length) return 0.0;
    int qi = 0;
    int firstMatch = -1;
    int lastMatch = -1;
    for (int ti = 0; ti < target.length && qi < q.length; ti++) {
      if (target.codeUnitAt(ti) == q.codeUnitAt(qi)) {
        if (firstMatch == -1) firstMatch = ti;
        lastMatch = ti;
        qi++;
      }
    }
    if (qi < q.length) return 0.0;
    final span = (lastMatch - firstMatch + 1);
    return q.length / span;
  }

  /// Scores a single query against a single candidate string (`0.0` = no match).
  static double scoreSingle(String rawQuery, String rawTarget) {
    final normQ = _normalize(rawQuery);
    final normT = _normalize(rawTarget);
    if (normQ.isEmpty || normT.isEmpty) return 0.0;

    final compQ = _compact(rawQuery);
    final compT = _compact(rawTarget);
    final strippedQ = _stripArticle(compQ);
    final strippedT = _stripArticle(compT);

    // 1. Exact matches
    if (compQ == compT || strippedQ == strippedT) return 100.0;

    // 2. Prefix matches (full, article-stripped, or individual word prefix)
    if (compT.startsWith(compQ) || strippedT.startsWith(strippedQ)) {
      return 94.0;
    }
    final words = normT.split(' ');
    for (final w in words) {
      if (w.isNotEmpty && (w == compQ || _stripArticle(w) == strippedQ)) {
        return 93.0;
      }
      if (w.length >= 2 &&
          (w.startsWith(compQ) || _stripArticle(w).startsWith(strippedQ))) {
        return 90.0;
      }
    }

    // 3. Direct substring match
    if (compT.contains(compQ) || strippedT.contains(strippedQ)) {
      return 86.0;
    }

    // 4. Phonetic match (handles yaseen/yasin, bakara/baqarah, sayakul/sayaqool)
    final phonQ = _phonetic(strippedQ);
    final phonT = _phonetic(strippedT);
    final phonFullT = _phonetic(compT);
    if (phonQ.isNotEmpty) {
      if (phonQ == phonT || phonQ == phonFullT) return 91.0;
      if (phonT.startsWith(phonQ) || phonFullT.startsWith(phonQ)) return 87.0;
      if (phonT.contains(phonQ) || phonFullT.contains(phonQ)) return 83.0;
    }

    // 5. Fuzzy edit-distance (Levenshtein) against full target & words
    double bestFuzzy = 0.0;
    final targetsToCompare = <String>{
      compT,
      strippedT,
      if (phonT.isNotEmpty) phonT,
      ...words.where((w) => w.length >= 3),
      ...words.where((w) => w.length >= 3).map(_phonetic),
    };

    for (final qVariant in <String>{
      compQ,
      strippedQ,
      if (phonQ.isNotEmpty) phonQ,
    }) {
      if (qVariant.length < 2) continue;
      for (final cand in targetsToCompare) {
        if (cand.isEmpty) continue;
        // Compare against prefix of same length for partial typing with typos
        final prefixCand = cand.length > qVariant.length + 1
            ? cand.substring(0, qVariant.length + 1)
            : cand;

        for (final targetSlice in <String>{cand, prefixCand}) {
          final maxLen = math.max(qVariant.length, targetSlice.length);
          if ((qVariant.length - targetSlice.length).abs() > 3) continue;
          final dist = _damerauLevenshtein(qVariant, targetSlice);
          final allowedDist = qVariant.length <= 3
              ? 1
              : (qVariant.length <= 6 ? 2 : 3);
          if (dist <= allowedDist) {
            final similarity = 1.0 - (dist / maxLen);
            if (similarity >= 0.6) {
              final firstCharBonus =
                  qVariant.codeUnitAt(0) == targetSlice.codeUnitAt(0)
                  ? 4.0
                  : 0.0;
              final s = 60.0 + similarity * 20.0 + firstCharBonus;
              if (s > bestFuzzy) bestFuzzy = s;
            }
          }
        }
      }
    }
    if (bestFuzzy > 0) return bestFuzzy;

    // 6. Subsequence / initials match (e.g. "alm" -> "Alif Lam Meem", "bqrh" -> "Baqarah")
    if (compQ.length >= 3) {
      // Initials check (e.g. "alm" -> Alif Lam Meem)
      if (words.length >= compQ.length) {
        final initials = words.where((w) => w.isNotEmpty).map((w) => w[0]).join();
        if (initials.startsWith(compQ)) return 75.0;
      }
      final subRatio = math.max(
        _subsequenceRatio(strippedQ, strippedT),
        _subsequenceRatio(compQ, compT),
      );
      if (subRatio >= 0.55) {
        return 45.0 + subRatio * 15.0;
      }
    }

    return 0.0;
  }

  static double scoreSurah(String rawQuery, Surah surah) {
    final norm = _normalize(rawQuery);
    if (norm.isEmpty) return 0.0;

    // Handle explicit "surah 36" / "সূরা ৩৬" or plain number "36"
    final strippedPrefix = norm
        .replaceFirst(RegExp(r'^(surah|sura|সূরা|সুরা)\s*'), '')
        .trim();
    final hasSurahKeyword = strippedPrefix.length != norm.length;

    final parsedNum = int.tryParse(strippedPrefix);
    if (parsedNum != null) {
      if (parsedNum == surah.id) return hasSurahKeyword ? 100.0 : 95.0;
      if (!hasSurahKeyword && '${surah.id}'.startsWith(strippedPrefix)) {
        return 70.0;
      }
      return 0.0;
    }

    final effectiveQuery = strippedPrefix.isEmpty ? rawQuery : strippedPrefix;
    double best = 0.0;
    for (final field in [surah.name, surah.nameBn, surah.arabic]) {
      final s = scoreSingle(effectiveQuery, field);
      if (s > best) best = s;
    }
    return hasSurahKeyword && best > 0 ? math.min(100.0, best + 5.0) : best;
  }

  static double scorePara(String rawQuery, Map<String, dynamic> para) {
    final norm = _normalize(rawQuery);
    if (norm.isEmpty) return 0.0;

    final int id = para['id'] as int;
    final String nameEn = (para['name'] ?? '').toString();
    final String nameBn = (para['name_bn'] ?? '').toString();

    // Handle explicit "para 30" / "juz 30" / "পারা ৩০" or plain number "30"
    final strippedPrefix = norm
        .replaceFirst(RegExp(r'^(para|parah|juz|sipara|পারা)\s*'), '')
        .trim();
    final hasParaKeyword = strippedPrefix.length != norm.length;

    final parsedNum = int.tryParse(strippedPrefix);
    if (parsedNum != null) {
      if (parsedNum == id) return hasParaKeyword ? 100.0 : 94.0;
      if (!hasParaKeyword && '$id'.startsWith(strippedPrefix)) {
        return 68.0;
      }
      return 0.0;
    }

    // Special common alias: "amma" / "amma para" -> Para 30
    final effectiveQuery = strippedPrefix.isEmpty ? rawQuery : strippedPrefix;
    double best = 0.0;
    for (final field in [nameEn, nameBn, 'Para $id', 'পারা $id']) {
      final s = scoreSingle(effectiveQuery, field);
      if (s > best) best = s;
    }
    return hasParaKeyword && best > 0 ? math.min(100.0, best + 5.0) : best;
  }

  static List<Surah> filterSurahs(String query, List<Surah> surahs) {
    if (query.trim().isEmpty) return surahs;
    final scored = <({Surah surah, double score})>[];
    for (final s in surahs) {
      final sc = scoreSurah(query, s);
      if (sc > 0) scored.add((surah: s, score: sc));
    }
    scored.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      return cmp != 0 ? cmp : a.surah.id.compareTo(b.surah.id);
    });
    return scored.map((e) => e.surah).toList();
  }

  static List<Map<String, dynamic>> filterParas(
    String query,
    List<Map<String, dynamic>> paras,
  ) {
    if (query.trim().isEmpty) return paras;
    final scored = <({Map<String, dynamic> para, double score})>[];
    for (final p in paras) {
      final sc = scorePara(query, p);
      if (sc > 0) scored.add((para: p, score: sc));
    }
    scored.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      return cmp != 0 ? cmp : (a.para['id'] as int).compareTo(b.para['id'] as int);
    });
    return scored.map((e) => e.para).toList();
  }

  static List<ScoredSearchItem> searchAll({
    required String query,
    required List<Surah> surahs,
    required List<Map<String, dynamic>> paras,
  }) {
    if (query.trim().isEmpty) return const [];
    final results = <ScoredSearchItem>[];
    for (final s in surahs) {
      final sc = scoreSurah(query, s);
      if (sc > 0) results.add(ScoredSearchItem.surah(s, sc));
    }
    for (final p in paras) {
      final sc = scorePara(query, p);
      if (sc > 0) results.add(ScoredSearchItem.para(p, sc));
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }
}
