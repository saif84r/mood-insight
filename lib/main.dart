import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MoodInsightApp());
}

class MoodInsightApp extends StatelessWidget {
  const MoodInsightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mood Insight',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8A2BE2),
          secondary: Color(0xFF00BFFF),
        ),
        fontFamily: 'Cairo', // احذف السطر لو مش ضايف خط
      ),
      home: const HomePage(),
    );
  }
}
