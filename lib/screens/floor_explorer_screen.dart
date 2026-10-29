import 'package:flutter/material.dart';
import 'package:lpu_navigator/widgets/image_url.dart';

import '../models/building.dart';
import '../models/floor.dart';
import '../models/room.dart';
import '../services/campus_repository.dart';

class FloorExplorerScreen extends StatefulWidget {
  const FloorExplorerScreen({
    super.key,
    required this.repository,
    required this.buildingId,
    this.initialFloorId,
  });
  final CampusRepository repository;
  final String buildingId;
  final String? initialFloorId;

  @override
  State<FloorExplorerScreen> createState() => _FloorExplorerScreenState();
}

class _FloorExplorerScreenState extends State<FloorExplorerScreen> {
  String? _floorId;

  @override
  Widget build(BuildContext context) {
    final building = widget.repository.findBuilding(widget.buildingId);
    if (building == null){
       return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Building not found.')),
      );
    }
     
    _floorId ??=
        widget.initialFloorId ??
        (building.floors.isNotEmpty ? building.floors.first.id : null);
    final floorMatches = building.floors.where((f) => f.id == _floorId);
    final floor = floorMatches.isEmpty ? null : floorMatches.first;
    return Scaffold(
      appBar: AppBar(title: Text('${building.name} (${building.blockNumber})')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: ImageUrl(
                imageUrl: 'https://imgs.search.brave.com/M2YLbOooxhjX5MB6uR2CRMmre62Z3HqmXb1mtqKuJiY/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly93d3cu/Y29sbGVnZWJhdGNo/LmNvbS9zdGF0aWMv/Y2xnLWdhbGxlcnkv/bHB1LWphbGFuZGhh/ci0zNjA1Mjcud2Vi/cA',
                category: building.category,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                building.description.isEmpty
                    ? 'No description added yet.'
                    : building.description,
                textAlign: TextAlign.start,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (building.facilities.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: 8,
                runSpacing: 4,
                children: building.facilities
                    .map((f) => Chip(label: Text(f)))
                    .toList(),
              ),
            ),
          const SizedBox(height: 16),
          if (building.floors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: DropdownButtonFormField<String>(
                initialValue: floor?.id,
                decoration: InputDecoration(
                  labelText: 'Select floor (${building.floors.length})',
                  labelStyle: TextStyle(color: Colors.grey[600]),
                ),
                items: building.floors
                    .map(
                      (f) => DropdownMenuItem(value: f.id, child: Text(f.name)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _floorId = value),
              ),
            ),
          Expanded(
            child: floor == null
                ? const Center(
                    child: Text('No floor layout yet. Add floors from Manage.'),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F6F8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Text(floor.name, style: Theme.of(context).textTheme.titleLarge),
                            Text(
                              'Total Rooms: ${floor.rooms.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (floor.rooms.isEmpty)
                              const Text('No rooms added to this floor.')
                            else
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: floor.rooms
                                    .map(
                                      (r) => _RoomTile(
                                        room: r,
                                        onTap: () => _showRoom(
                                          context,
                                          building,
                                          floor,
                                          r,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _showRoom(
    BuildContext context,
    CampusBuilding building,
    CampusFloor floor,
    CampusRoom room,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          8,
          22,
          24 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(room.name, style: Theme.of(ctx).textTheme.headlineMedium),
              const SizedBox(height: 5),
              Text(
                '${building.blockNumber} · ${floor.name} · ${room.number}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              _detailRow('Purpose', room.purpose),
              _detailRow('Department', room.department),
              _detailRow('In-charge', room.inCharge),
              _detailRow('Official contact', room.contact),
              _detailRow('Hours', room.hours),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    room.verified ? Icons.verified_rounded : Icons.info_outline,
                    color: room.verified ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      room.verified
                          ? 'Information marked as verified'
                          : 'Information not yet verified',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(label, style: const TextStyle(color: Color(0xFF687080))),
        ),
        Expanded(child: Text(value.isEmpty ? 'Not provided' : value)),
      ],
    ),
  );
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room, required this.onTap});
  final CampusRoom room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 100,
    height: 68,
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFDCE2EB)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.meeting_room_outlined, color: Color(0xFF2563EB)),
              const SizedBox(height: 3),
              Text(
                room.number,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
