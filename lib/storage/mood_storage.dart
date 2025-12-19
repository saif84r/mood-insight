import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';

class MoodStorage {
  static Future<void> save(MoodEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(entry.date, jsonEncode(entry.toJson()));
  }

  static Future<void> update(MoodEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(entry.date, jsonEncode(entry.toJson()));
  }

  static Future<void> delete(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(date);
  }

  static Future<bool> exists(String date) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(date);
  }

  static Future<List<MoodEntry>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().toList()..sort();

    List<MoodEntry> list = [];

    for (final k in keys) {
      final raw = prefs.getString(k);
      if (raw == null) continue;

      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic> && decoded.containsKey('mood')) {
          list.add(MoodEntry.fromJson(decoded));
        }
      } catch (_) {}
    }

    return list;
  }
}
