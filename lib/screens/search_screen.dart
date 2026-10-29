import 'package:flutter/material.dart';
import 'package:lpu_navigator/screens/floor_explorer_screen.dart';
import '../models/room.dart';
import '../services/campus_repository.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.repository, this.initialQuery = ''});
  final CampusRepository repository;
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _controller.addListener(_update);
  }

  void _update() => setState(() {});
  @override
  void dispose() { _controller.removeListener(_update); _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final q = _controller.text.trim().toLowerCase();
    final buildings = widget.repository.campus.buildings;
    final matches = buildings.where((b) =>
      q.isEmpty || [
        b.name, b.blockNumber, b.description, b.category, ...b.facilities,
      ].any((s) => s.toLowerCase().contains(q)) ||
      b.floors.any((f) => f.rooms.any((r) => _roomMatches(r, q)))
    ).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search campus')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Room, block, office or facility'),
          )),
        Expanded(child: matches.isEmpty
          ? const Center(child: Text('No matching places. Try another keyword.'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: matches.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final b = matches[index];
                final roomMatches = <String>[];
                for (final f in b.floors) {
                  for (final r in f.rooms) {
                    if (q.isNotEmpty && _roomMatches(r, q)) roomMatches.add('${r.number} · ${r.name}');
                  }
                }
                return Card(child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFEAF0FF), child: Icon(Icons.place_outlined, color: Color(0xFF2563EB))),
                  title: Text(b.name),
                  subtitle: Text([b.blockNumber, if (roomMatches.isNotEmpty) roomMatches.take(2).join(', ')].where((s) => s.isNotEmpty).join(' · ')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                    FloorExplorerScreen(repository: widget.repository, buildingId: b.id))),
                ));
              },
            )),
      ]),
    );
  }

  bool _roomMatches(CampusRoom r, String q) => [
    r.number, r.name, r.purpose, r.department, r.inCharge,
  ].any((s) => s.toLowerCase().contains(q));
}
