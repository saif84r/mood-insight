class MoodEntry {
  final String date;
  final String mood;
  final String note;

  MoodEntry({
    required this.date,
    required this.mood,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'mood': mood,
        'note': note,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      date: json['date'],
      mood: json['mood'],
      note: json['note'] ?? '',
    );
  }
}
