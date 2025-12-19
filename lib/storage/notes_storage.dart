import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String date;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "content": content,
        "date": date,
      };

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json["id"],
      title: json["title"],
      content: json["content"],
      date: json["date"],
    );
  }
}

class NotesStorage {
  static const String key = "notes_list";

  static Future<List<NoteModel>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);

    if (raw == null) return [];

    final List decoded = jsonDecode(raw);
    return decoded.map((e) => NoteModel.fromJson(e)).toList();
  }

  static Future<void> saveNotes(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(notes.map((e) => e.toJson()).toList());
    await prefs.setString(key, encoded);
  }
}
