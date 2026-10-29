import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onTap,
    this.hint = 'Search for block, room...',
  });
  final TextEditingController controller;
  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: true,
    onTap: onTap,
    decoration: InputDecoration(
      hintText: hint,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      prefixIcon: const Icon(Icons.search_rounded),
      //suffixIcon: const Icon(Icons.person_outlined),
    ),
  );
}
