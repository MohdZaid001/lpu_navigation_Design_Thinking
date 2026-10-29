import 'package:flutter/material.dart';
import 'package:lpu_navigator/screens/editor_screen.dart';
import 'package:lpu_navigator/services/campus_repository.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.repository,
  });

  final CampusRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
      ),
      body: Center(
        child: TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditorScreen(
                  repository: repository,
                ),
              ),
            );
          },
          child: const Text('Edit Building Page'),
        ),
      ),
    );
  }
}
