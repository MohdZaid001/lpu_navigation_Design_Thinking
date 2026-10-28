import 'package:flutter/material.dart';
import '../services/campus_repository.dart';
import 'floor_explorer_screen.dart';

class BuildingDetailScreen extends StatelessWidget {
  const BuildingDetailScreen({super.key, required this.repository, required this.buildingId});
  final CampusRepository repository;
  final String buildingId;

  @override
  Widget build(BuildContext context) {
    final building = repository.findBuilding(buildingId);
    if (building == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Building not found. It may have been deleted.')));
    }
    return Scaffold(
      appBar: AppBar(title: Text(building.blockNumber.isEmpty ? 'Building details' : building.blockNumber)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(height: 150, decoration: BoxDecoration(
          color: const Color(0xFFEAF0FF), borderRadius: BorderRadius.circular(22)),
          child: const Icon(Icons.apartment_rounded, size: 70, color: Color(0xFF2563EB))),
        const SizedBox(height: 18),
        Text(building.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(building.description.isEmpty ? 'No description added yet.' : building.description),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          Chip(label: Text(building.category)),
          Chip(label: Text('${building.floors.length} floor(s)')),
          Chip(label: Text('${building.floors.fold<int>(0, (sum, f) => sum + f.rooms.length)} room(s)')),
        ]),
        const SizedBox(height: 18),
        Text('Facilities', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (building.facilities.isEmpty) const Text('Facilities not added yet.')
        else Wrap(spacing: 8, children: building.facilities.map((f) => Chip(label: Text(f))).toList()),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
            FloorExplorerScreen(repository: repository, buildingId: building.id))),
          icon: const Icon(Icons.layers_outlined),
          label: const Text('Explore floors & rooms'),
        ),
        const SizedBox(height: 24),
        Text('Floors', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        ...building.floors.map((f) => Card(child: ListTile(
          leading: const Icon(Icons.layers_outlined),
          title: Text(f.name),
          subtitle: Text('${f.rooms.length} room(s)'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
            FloorExplorerScreen(repository: repository, buildingId: building.id, initialFloorId: f.id))),
        ))),
        const SizedBox(height: 12),
        Text('Location and room details must be verified before use for real-world navigation.',
          style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
