import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Define the Data Model
class Surah {
  final int id;
  final String name;
  final String arabic;
  final String nameBn;
  final String type;
  final int ayahs;
  final int startPage;

  Surah({
    required this.id,
    required this.name,
    required this.arabic,
    required this.nameBn,
    required this.type,
    required this.ayahs,
    required this.startPage,
  });

  // Factory to parse from JSON
  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'],
      name: json['name'],
      nameBn: json['name_bn'],
      arabic: json['arabic'],
      type: json['type'],
      ayahs: json['ayahs'],
      startPage: json['start_page'],
    );
  }
}

// 2. Create the Provider
final surahMetadataProvider = FutureProvider<List<Surah>>((ref) async {
  final String response = await rootBundle.loadString(
    'assets/data/metadata.json',
  );
  final List<dynamic> data = json.decode(response);
  return data.map((item) => Surah.fromJson(item)).toList();
});

final paraMetadataProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final String response = await rootBundle.loadString(
    'assets/data/para_metadata.json',
  );
  final data = await json.decode(response);
  return List<Map<String, dynamic>>.from(data);
});
