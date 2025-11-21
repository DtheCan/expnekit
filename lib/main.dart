import 'package:flutter/material.dart';
import 'expert_system_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Экспертная система выбора страны для отдыха',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: const ExpertSystemScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}