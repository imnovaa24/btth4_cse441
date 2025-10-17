import 'package:flutter/material.dart';
import 'screens/survey_screen.dart';
import 'screens/map_screen.dart';

void main() {
  runApp(const SchoolyardMapApp());
}

class SchoolyardMapApp extends StatelessWidget {
  const SchoolyardMapApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bản đồ Sân trường',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SurveyScreen(),
        '/map': (context) => const MapScreen(),
      },
    );
  }
}