import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafezi_al_quran/features/index/providers/metadata_provider.dart';
import 'package:hafezi_al_quran/features/quran_reader/utils/fuzzy_search.dart';

void main() {
  test('FuzzySearch matches Surahs and Paras with typos and transliterations', () {
    final surahs =
        (json.decode(File('assets/data/metadata.json').readAsStringSync())
                as List)
            .map((e) => Surah.fromJson(e))
            .toList();
    final paras = List<Map<String, dynamic>>.from(
      json.decode(File('assets/data/para_metadata.json').readAsStringSync()),
    );

    expect(
      FuzzySearch.filterSurahs('yaseen', surahs).first.name,
      equals('Ya-Sin'),
    );
    expect(
      FuzzySearch.filterSurahs('bakara', surahs).first.name,
      equals('Al-Baqarah'),
    );
    expect(
      FuzzySearch.filterSurahs('fathia', surahs).first.name,
      equals('Al-Fatihah'),
    );
    expect(
      FuzzySearch.filterSurahs('kahaf', surahs).first.name,
      equals('Al-Kahf'),
    );
    expect(
      FuzzySearch.filterParas('sayakul', paras).first['id'],
      equals(2),
    );
    expect(
      FuzzySearch.filterParas('muhsanat', paras).first['id'],
      equals(5),
    );
    expect(
      FuzzySearch.filterParas('amma', paras).first['id'],
      equals(30),
    );
    expect(
      FuzzySearch.searchAll(
        query: 'para 30',
        surahs: surahs,
        paras: paras,
      ).first.isPara,
      isTrue,
    );
  });
}
