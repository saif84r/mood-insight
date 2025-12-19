import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../storage/mood_storage.dart';

class EditPage extends StatefulWidget {
  final MoodEntry entry;

  const EditPage({super.key, required this.entry});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late String selectedMood;
  late TextEditingController noteController;

  final List<Map<String, dynamic>> moods = [
    {"emoji": "😄", "label": "سعيد", "color": Colors.greenAccent},
    {"emoji": "🙂", "label": "مبسوط هادي", "color": Colors.lightGreenAccent},
    {"emoji": "🤩", "label": "متحمس", "color": Colors.blueAccent},
    {"emoji": "😐", "label": "عادي", "color": Colors.orangeAccent},
    {"emoji": "😕", "label": "ملخبط", "color": Colors.deepOrangeAccent},
    {"emoji": "😰", "label": "متوتر", "color": Colors.deepPurpleAccent},
    {"emoji": "😔", "label": "حزين", "color": Colors.redAccent},
    {"emoji": "😫", "label": "مرهق", "color": Colors.brown},
    {"emoji": "🤍", "label": "ممتن", "color": Colors.pinkAccent},
  ];

  @override
  void initState() {
    super.initState();
    selectedMood = widget.entry.mood;
    noteController = TextEditingController(text: widget.entry.note);
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Widget moodCircle(Map<String, dynamic> mood) {
    final bool isSelected = selectedMood == mood["label"];

    return GestureDetector(
      onTap: () => setState(() => selectedMood = mood["label"]),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: mood["color"].withOpacity(0.8),
                    blurRadius: 22,
                    spreadRadius: 4,
                  )
                ]
              : [],
          gradient: LinearGradient(
            colors: isSelected
                ? [mood["color"], Colors.white10]
                : [Colors.white10, Colors.white10],
          ),
        ),
        child: Text(
          mood["emoji"],
          style: const TextStyle(fontSize: 36),
        ),
      ),
    );
  }

  Future<void> saveChanges() async {
    final updated = MoodEntry(
      date: widget.entry.date,
      mood: selectedMood,
      note: noteController.text,
    );

    await MoodStorage.update(updated);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0D0D0F),
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("تعديل اليوم"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // التاريخ
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      color: Colors.white54, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    widget.entry.date,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "عدّل مزاجك:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            Wrap(
              alignment: WrapAlignment.center,
              children: moods.map((m) => moodCircle(m)).toList(),
            ),

            const SizedBox(height: 20),

            const Text(
              "عدّل ملاحظتك:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: noteController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "اكتب اللي حاسس بيه هنا…",
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveChanges,
                icon: const Icon(Icons.check),
                label: const Text(
                  "حفظ التعديلات",
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
