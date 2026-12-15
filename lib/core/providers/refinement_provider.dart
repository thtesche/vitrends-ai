import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RefinementWordsNotifier extends AsyncNotifier<Map<String, int>> {
  static const _storageKey = 'refinement_words_counts';

  @override
  Future<Map<String, int>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr != null) {
      final Map<String, dynamic> decoded = jsonDecode(jsonStr);
      return decoded.map((key, value) => MapEntry(key, value as int));
    } else {
      // Default words for better UX at start
      return {
        'Vollkorn': 5,
        'Zuckerfrei': 4,
        'Hausgemacht': 3,
        'Bio': 2,
        'Low Carb': 2,
        'Frisch': 1,
        'Vegan': 1,
      };
    }
  }

  Future<void> incrementWord(String word) async {
    final cleanWord = word.trim();
    if (cleanWord.isEmpty) return;

    final currentMap = state.value ?? {};
    final nextMap = Map<String, int>.from(currentMap);
    nextMap[cleanWord] = (nextMap[cleanWord] ?? 0) + 1;

    state = AsyncValue.data(nextMap);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(nextMap));
  }
}

final refinementWordsProvider =
    AsyncNotifierProvider<RefinementWordsNotifier, Map<String, int>>(
      () => RefinementWordsNotifier(),
    );
