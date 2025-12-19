import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mood_entry.dart';
import '../storage/mood_storage.dart';
import 'history_page.dart';
import 'stats_page.dart';
import 'notes_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? selectedMood;
  String selectedMoodName = "";
  String note = '';
  String advice = "";
  String movieSuggestion = "";
  DateTime selectedDate = DateTime.now();

  String get formattedDate => DateFormat('yyyy-MM-dd').format(selectedDate);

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

  final List<String> positiveMessages = [
    "استمر كده… واضح إنك ماشي في طريق جميل!",
    "حلو جدًا… حافظ على الطاقة دي!",
    "مبسوط إن يومك حلو… خليه يكمل كده!",
    "إنت بتتقدم حتى لو خطوة صغيرة.",
    "استمتع باللحظة… تستاهل كل خير.",
  ];

  final List<String> negativeMessages = [
    "ولا يهمك… كل حاجة بتعدّي.",
    "خد نفس عميق… إنت أقوى من اللي بيحصل.",
    "مشاعرك حقيقية ومفهومة… وهتتحسن.",
    "إدي لنفسك وقت… مفيش حد دايمًا تمام.",
    "إنت مش لوحدك… وهتعدّي بإذن الله.",
  ];

  final Map<String, List<String>> moodMovies = {
    "سعيد": [
      "The Secret Life of Walter Mitty",
      "Paddington",
      "La La Land",
      "Sing",
      "The Intern",
    ],
    "مبسوط هادي": [
      "About Time",
      "Chef",
      "Julie & Julia",
      "The Hundred-Foot Journey",
    ],
    "متحمس": ["Whiplash", "Ford v Ferrari", "The Social Network", "Rush"],
    "عادي": ["The Truman Show", "The Pursuit of Happyness", "Cast Away"],
    "ملخبط": ["Inside Out", "Soul", "The Perks of Being a Wallflower"],
    "متوتر": ["A Beautiful Mind", "The Martian", "The Imitation Game"],
    "حزين": [
      "The Pursuit of Happyness",
      "Life of Pi",
      "The Green Mile",
      "Wonder",
    ],
    "مرهق": [
      "The Secret Life of Walter Mitty",
      "Eat Pray Love",
      "The Way Back",
    ],
    "ممتن": ["The Bucket List", "Wonder", "Pay It Forward"],
  };

  // ---------------- DATE PICKER ----------------
  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(), // 👈 يمنع الأيام اللي لسه مجتش
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String getRandomMessage(String mood) {
    final isPositive = mood.contains("سعيد") ||
        mood.contains("مبسوط") ||
        mood.contains("متحمس") ||
        mood.contains("ممتن");

    if (isPositive) {
      positiveMessages.shuffle();
      return positiveMessages.first;
    } else {
      negativeMessages.shuffle();
      return negativeMessages.first;
    }
  }

  String getRandomMovie(String mood) {
    final list = moodMovies[mood] ?? [];
    if (list.isEmpty) return "";
    list.shuffle();
    return list.first;
  }

  Future<void> saveMood() async {
    if (selectedMood == null) {
      showMsg('تنبيه', 'اختار مزاج الأول');
      return;
    }

    if (await MoodStorage.exists(formattedDate)) {
      showMsg('تنبيه', 'اليوم ده متسجل قبل كده');
      return;
    }

    await MoodStorage.save(
      MoodEntry(date: formattedDate, mood: selectedMood!, note: note),
    );

    setState(() {
      selectedMood = null;
      selectedMoodName = "";
      note = '';
      advice = "";
      movieSuggestion = "";
    });

    showMsg('تم', 'اتحفظ مزاجك بنجاح 🤍');
  }

  void showMsg(String t, String m) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1D),
        title: Text(t),
        content: Text(m),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget moodCircle(Map<String, dynamic> mood) {
    final bool isSelected = selectedMood == mood["label"];

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMood = mood["label"];
          selectedMoodName = mood["label"];
          advice = getRandomMessage(selectedMood!);
          movieSuggestion = getRandomMovie(selectedMood!);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: mood["color"].withOpacity(0.8),
                    blurRadius: 25,
                    spreadRadius: 5,
                  ),
                ]
              : [],
          gradient: LinearGradient(
            colors: isSelected
                ? [mood["color"], Colors.white10]
                : [Colors.white10, Colors.white10],
          ),
        ),
        child: Text(mood["emoji"], style: const TextStyle(fontSize: 40)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D0D0F), Color(0xFF1A1A2E), Color(0xFF16213E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text("Mood Insight"),
          actions: [
            IconButton(
              icon: const Icon(Icons.book),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotesPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.bar_chart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StatsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryPage()),
                );
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.purpleAccent,
          onPressed: saveMood,
          child: const Icon(Icons.check, size: 30),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // HEADER
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: pickDate,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormat('yyyy/MM/dd').format(selectedDate),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.calendar_month, color: Colors.white54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "إزيك النهارده؟ اختار مزاجك",
                    style: TextStyle(fontSize: 18, color: Colors.white54),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Wrap(
              alignment: WrapAlignment.center,
              children: moods.map((m) => moodCircle(m)).toList(),
            ),

            if (selectedMoodName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  selectedMoodName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            if (advice.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  advice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ),

            if (movieSuggestion.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: [
                    const Text(
                      "🎬 ترشيح فيلم مناسب لمزاجك:",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      movieSuggestion,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            TextField(
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "تحب تحكي حاجة؟",
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => note = v,
            ),
          ],
        ),
      ),
    );
  }
}
