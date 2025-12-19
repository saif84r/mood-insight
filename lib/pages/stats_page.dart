import 'package:flutter/material.dart';
import '../storage/mood_storage.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int positive = 0;
  int neutral = 0;
  int negative = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    final all = await MoodStorage.loadAll();

    positive = 0;
    neutral = 0;
    negative = 0;

    for (var e in all) {
      if (_isPositive(e.mood))
        positive++;
      else if (_isNeutral(e.mood))
        neutral++;
      else if (_isNegative(e.mood)) negative++;
    }

    setState(() => loading = false);
  }

  bool _isPositive(String mood) {
    return mood.contains('سعيد') ||
        mood.contains('مبسوط') ||
        mood.contains('متحمس') ||
        mood.contains('ممتن');
  }

  bool _isNeutral(String mood) {
    return mood.contains('عادي') || mood.contains('ملخبط');
  }

  bool _isNegative(String mood) {
    return mood.contains('متوتر') ||
        mood.contains('حزين') ||
        mood.contains('مرهق');
  }

  String getAnalysis() {
    if (positive >= neutral && positive >= negative) {
      return "مزاجك إيجابي أغلب الوقت 🤍";
    } else if (negative > positive && negative > neutral) {
      return "الأيام السلبية كانت أكتر… حاول تهتم بنفسك 🌿";
    } else {
      return "مزاجك متوازن في أغلب الأيام ✨";
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = positive + neutral + negative;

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
          title: const Text("الإحصائيات"),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : total == 0
                ? const Center(
                    child: Text(
                      "مفيش بيانات كفاية لعرض الإحصائيات",
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          "تحليل مزاجك",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          child: CustomPaint(
                            painter: PieChartPainter(
                              positive: positive,
                              neutral: neutral,
                              negative: negative,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        statCard("إيجابي 🌈", positive, Colors.greenAccent),
                        statCard("متوازن ⚖️", neutral, Colors.orangeAccent),
                        statCard("سلبي 🌧️", negative, Colors.redAccent),
                        const SizedBox(height: 30),
                        Text(
                          getAnalysis(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget statCard(String title, int value, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          const Spacer(),
          Text(
            "$value يوم",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final int positive;
  final int neutral;
  final int negative;

  PieChartPainter({
    required this.positive,
    required this.neutral,
    required this.negative,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = positive + neutral + negative;
    if (total == 0) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40
      ..strokeCap = StrokeCap.butt; // بدون الأطراف المستديرة

    double start = -90;

    double posSweep = (positive / total) * 360;
    double neuSweep = (neutral / total) * 360;
    double negSweep = (negative / total) * 360;

    paint.color = Colors.greenAccent;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      radians(start),
      radians(posSweep),
      false,
      paint,
    );
    start += posSweep;

    paint.color = Colors.orangeAccent;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      radians(start),
      radians(neuSweep),
      false,
      paint,
    );
    start += neuSweep;

    paint.color = Colors.redAccent;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      radians(start),
      radians(negSweep),
      false,
      paint,
    );
  }

  double radians(double deg) => deg * 3.141592 / 180;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
