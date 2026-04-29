import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// This provider fetches and decodes the 604 pages into memory
final quranPagesProvider = FutureProvider<List<List<String>>>((ref) async {
  // Load the raw JSON string from assets
  final String response = await rootBundle.loadString('assets/data/pages.json');

  // Decode the JSON into a dynamic list
  final List<dynamic> data = json.decode(response);

  // Cast it strongly to our expected type: List of Pages, where a Page is a List of Strings (lines)
  return data.map((page) => List<String>.from(page)).toList();
});
