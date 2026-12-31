import 'dart:convert';
import 'dart:io';

void main() async {
  stdout.writeln(
    'Updating local metadata.json with Hafezi 611-page format...',
  );

  // The exact starting pages for all 114 Surahs in the 15-line Indo-Pak (Hafezi) Mushaf

  final hafeziStartPages = [
    1,
    2,
    50,
    77,
    106,
    128,
    151,
    177,
    187,
    208,
    221,
    235,
    249,
    255,
    261,
    267,
    282,
    293,
    305,
    312,
    322,
    331,
    342,
    350,
    359,
    366,
    376,
    385,
    396,
    404,
    411,
    415,
    418,
    428,
    434,
    440,
    445,
    452,
    458,
    467,
    477,
    483,
    489,
    495,
    498,
    502,
    506,
    511,
    515,
    518,
    520,
    523,
    526,
    528,
    531,
    534,
    537,
    542,
    545,
    549,
    551,
    553,
    554,
    556,
    558,
    560,
    562,
    564,
    567,
    569,
    571,
    573,
    576,
    578,
    580,
    582,
    584,
    586,
    587,
    589,
    590,
    591,
    592,
    594,
    595,
    596,
    597,
    597,
    598,
    600,
    600,
    601, //checked so far
    602,
    602,
    603,
    603,
    604,
    604,
    605,
    605,
    606,
    606,
    607,
    607,
    607, //checked so far
    608,
    608,
    608,
    608,
    609,
    609,
    609,
    610,
    610, //checked so far
  ];

  final file = File('assets/data/metadata.json');

  // Check if the file actually exists before trying to read it
  if (!await file.exists()) {
    stderr.writeln(
      'Error: Could not find assets/data/metadata.json. Check your folder structure!',
    );
    return;
  }

  // 1. Read the existing JSON file
  final String jsonString = await file.readAsString();

  // 2. Decode the JSON string into a Dart List
  final List<dynamic> metadata = jsonDecode(jsonString);

  // 3. Loop through and update ONLY the start_page
  for (int i = 0; i < metadata.length; i++) {
    if (i < hafeziStartPages.length) {
      metadata[i]['start_page'] = hafeziStartPages[i];
    }
  }

  // 4. Save the updated List back to the exact same file
  final encoder = JsonEncoder.withIndent('  ');
  await file.writeAsString(encoder.convert(metadata));

  stdout.writeln(
    '✅ Successfully updated local assets/data/metadata.json with new start pages!',
  );
}
