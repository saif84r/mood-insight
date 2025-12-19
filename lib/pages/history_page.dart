import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../storage/mood_storage.dart';
import 'edit_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<MoodEntry>> futureData;

  @override
  void initState() {
    super.initState();
    futureData = MoodStorage.loadAll();
  }

  void refresh() {
    setState(() {
      futureData = MoodStorage.loadAll();
    });
  }

  String emoji(String mood) {
    if (mood.contains('سعيد') || mood.contains('مبسوط')) return '😄';
    if (mood.contains('متحمس')) return '🤩';
    if (mood.contains('عادي')) return '😐';
    if (mood.contains('ملخبط')) return '😕';
    if (mood.contains('متوتر')) return '😰';
    if (mood.contains('مرهق')) return '😫';
    if (mood.contains('ممتن')) return '🤍';
    if (mood.contains('حزين')) return '😔';
    return '🙂';
  }

  Color moodColor(String mood) {
    if (mood.contains('سعيد') || mood.contains('مبسوط')) {
      return Colors.greenAccent;
    }
    if (mood.contains('متحمس')) {
      return Colors.blueAccent;
    }
    if (mood.contains('عادي')) {
      return Colors.orangeAccent;
    }
    if (mood.contains('ملخبط')) {
      return Colors.deepOrangeAccent;
    }
    if (mood.contains('متوتر')) {
      return Colors.deepPurpleAccent;
    }
    if (mood.contains('حزين')) {
      return Colors.redAccent;
    }
    if (mood.contains('مرهق')) {
      return Colors.brown;
    }
    if (mood.contains('ممتن')) {
      return Colors.pinkAccent;
    }
    return Colors.white;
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
          title: const Text("السجل"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: FutureBuilder<List<MoodEntry>>(
          future: futureData,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!;

            if (data.isEmpty) {
              return const Center(
                child: Text(
                  'مفيش بيانات 🤍',
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: data.length,
              itemBuilder: (context, i) {
                final e = data[i];

                return Stack(
                  children: [
                    // الخط الزمني
                    Positioned(
                      left: 30,
                      top: 0,
                      bottom: i == data.length - 1 ? 40 : 0,
                      child: Container(
                        width: 2,
                        color: Colors.white24,
                      ),
                    ),

                    // الدائرة
                    Positioned(
                      left: 20,
                      top: 20,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: moodColor(e.mood),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: moodColor(e.mood).withOpacity(0.7),
                              blurRadius: 15,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                      ),
                    ),

                    // الكارد
                    Container(
                      margin: const EdgeInsets.only(left: 60, bottom: 30),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: ListTile(
                        onTap: () async {
                          final changed = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditPage(entry: e),
                            ),
                          );

                          if (changed == true) refresh();
                        },
                        title: Text(
                          "${emoji(e.mood)}  ${e.date}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Text(
                          e.note.isEmpty ? "بدون ملاحظات" : e.note,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        trailing: IconButton(
                          icon:
                              const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () async {
                            await MoodStorage.delete(e.date);
                            refresh();
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
