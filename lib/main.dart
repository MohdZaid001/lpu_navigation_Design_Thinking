import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/campus_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = CampusRepository();
  await repository.initialize();
  runApp(LpuNavigatorApp(repository: repository));
}
