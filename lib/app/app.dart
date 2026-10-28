import 'package:flutter/material.dart';
import '../services/campus_repository.dart';
import '../screens/home_screen.dart';
import 'app_theme.dart';

class LpuNavigatorApp extends StatelessWidget {
  const LpuNavigatorApp({super.key, required this.repository});
  final CampusRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LPU Navigator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeScreen(repository: repository),
    );
  }
}
