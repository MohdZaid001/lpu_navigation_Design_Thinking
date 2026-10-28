import 'package:flutter/material.dart';
import '../models/building.dart';
import '../models/floor.dart';
import '../models/room.dart';
import '../services/campus_repository.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.repository});
  final CampusRepository repository;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  @override
  void initState() { super.initState(); widget.repository.addListener(_refresh); }
  @override
  void dispose() { widget.repository.removeListener(_refresh); super.dispose(); }
  void _refresh() { if (mounted) setState(() {}); }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    return Scaffold(
      appBar: AppBar(title: const Text('Campus manager')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editBuilding(),
        icon: const Icon(Icons.add),
        label: const Text('Add building'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
        Text('Current Buildings', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...repo.campus.buildings.map((b) => Card(
          child: ExpansionTile(
            leading: const Icon(Icons.apartment_rounded, color: Color(0xFF2563EB)),
            title: Text(b.name),
            subtitle: Text('${b.blockNumber} · ${b.floors.length} floor(s)'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: () => _editBuilding(existing: b), icon: const Icon(Icons.edit_outlined), label: const Text('Edit'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: () => _addFloor(b), icon: const Icon(Icons.layers_outlined), label: const Text('Add floor'))),
              ]),
              const SizedBox(height: 8),
              ...b.floors.map((f) => Card(
                color: const Color(0xFFF8F9FB),
                child: ExpansionTile(
                  title: Text(f.name),
                  subtitle: Text('${f.rooms.length} room(s)'),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  children: [
                    ...f.rooms.map((r) => ListTile(
                      dense: true,
                      title: Text('${r.number} · ${r.name}'),
                      subtitle: Text(r.purpose.isEmpty ? 'Purpose not specified' : r.purpose),
                      trailing: IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editRoom(b, f, existing: r)),
                      onLongPress: () => _confirmDelete('Delete room ${r.number}?', () => repo.deleteRoom(b.id, f.id, r.id)),
                    )),
                    FilledButton.tonalIcon(onPressed: () => _editRoom(b, f), icon: const Icon(Icons.add), label: const Text('Add room')),
                  ],
                ),
              )),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _confirmDelete('Delete ${b.name} and its rooms?', () => repo.deleteBuilding(b.id)),
                icon: const Icon(Icons.delete_outline), label: const Text('Delete building'),
              )),
            ],
          ),
        )),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => _confirmDelete('Reset all local changes and restore demo data?', () => repo.resetToBundledDemo()),
          icon: const Icon(Icons.restore_rounded),
          label: const Text('Reset to demo data'),
        ),
      ]),
    );
  }

  Future<void> _editBuilding({CampusBuilding? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final block = TextEditingController(text: existing?.blockNumber ?? '');
    final description = TextEditingController(text: existing?.description ?? '');
    final category = TextEditingController(text: existing?.category ?? 'Academic');
    final x = TextEditingController(text: (existing?.mapX ?? .5).toStringAsFixed(2));
    final y = TextEditingController(text: (existing?.mapY ?? .5).toStringAsFixed(2));
    final facilities = TextEditingController(text: existing?.facilities.join(', ') ?? '');
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(existing == null ? 'Add building' : 'Edit building'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Building name *')),
        TextField(controller: block, decoration: const InputDecoration(labelText: 'Block number / label')),
        TextField(controller: category, decoration: const InputDecoration(labelText: 'Category')),
        TextField(controller: description, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
        Row(children: [
          Expanded(child: TextField(controller: x, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Map X (0–1)'))),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: y, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Map Y (0–1)'))),
        ]),
        TextField(controller: facilities, decoration: const InputDecoration(labelText: 'Facilities (comma separated)')),
        const SizedBox(height: 8),
        const Text('Map X/Y are normalized positions. 0 is left/top; 1 is right/bottom.', style: TextStyle(fontSize: 12)),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
      ],
    ));
    if (ok == true && name.text.trim().isNotEmpty) {
      final building = existing ?? CampusBuilding(
        id: 'building-${DateTime.now().microsecondsSinceEpoch}',
        name: name.text.trim(), blockNumber: block.text.trim(),
      );
      building.name = name.text.trim();
      building.blockNumber = block.text.trim();
      building.description = description.text.trim();
      building.category = category.text.trim().isEmpty ? 'General' : category.text.trim();
      building.mapX = (double.tryParse(x.text) ?? .5).clamp(.05, .95);
      building.mapY = (double.tryParse(y.text) ?? .5).clamp(.05, .95);
      building.facilities = facilities.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (existing == null) {
        await widget.repository.addBuilding(building);
      }
      else {
        await widget.repository.updateBuilding(building);
      }
    }
    for (final c in [name, block, description, category, x, y, facilities]) { c.dispose(); }
  }

  Future<void> _addFloor(CampusBuilding building) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Add floor'),
      content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Floor name', hintText: 'Second Floor')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
      ],
    ));
    if (ok == true && controller.text.trim().isNotEmpty) {
      await widget.repository.addFloor(building.id, CampusFloor(
        id: 'floor-${DateTime.now().microsecondsSinceEpoch}', name: controller.text.trim()));
    }
    controller.dispose();
  }

  Future<void> _editRoom(CampusBuilding building, CampusFloor floor, {CampusRoom? existing}) async {
    final number = TextEditingController(text: existing?.number ?? '');
    final name = TextEditingController(text: existing?.name ?? '');
    final purpose = TextEditingController(text: existing?.purpose ?? '');
    final department = TextEditingController(text: existing?.department ?? '');
    final inCharge = TextEditingController(text: existing?.inCharge ?? '');
    final contact = TextEditingController(text: existing?.contact ?? '');
    final hours = TextEditingController(text: existing?.hours ?? '');
    var verified = existing?.verified ?? false;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) => AlertDialog(
      title: Text(existing == null ? 'Add room' : 'Edit room'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: number, decoration: const InputDecoration(labelText: 'Room number *')),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Room / office name *')),
        TextField(controller: purpose, decoration: const InputDecoration(labelText: 'Purpose / description'), maxLines: 2),
        TextField(controller: department, decoration: const InputDecoration(labelText: 'Department')),
        TextField(controller: inCharge, decoration: const InputDecoration(labelText: 'In-charge')),
        TextField(controller: contact, decoration: const InputDecoration(labelText: 'Official contact')),
        TextField(controller: hours, decoration: const InputDecoration(labelText: 'Opening hours')),
        CheckboxListTile(contentPadding: EdgeInsets.zero, value: verified, onChanged: (v) => setDialogState(() => verified = v ?? false), title: const Text('Information verified')),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
      ],
    )));
    if (ok == true && number.text.trim().isNotEmpty && name.text.trim().isNotEmpty) {
      final room = existing ?? CampusRoom(
        id: 'room-${DateTime.now().microsecondsSinceEpoch}',
        number: number.text.trim(), name: name.text.trim());
      room.number = number.text.trim();
      room.name = name.text.trim();
      room.purpose = purpose.text.trim();
      room.department = department.text.trim();
      room.inCharge = inCharge.text.trim();
      room.contact = contact.text.trim();
      room.hours = hours.text.trim();
      room.verified = verified;
      if (existing == null) {
        await widget.repository.addRoom(building.id, floor.id, room);
      }
      else {
        await widget.repository.updateRoom(building.id, floor.id, room);
      }
    }
    for (final c in [number, name, purpose, department, inCharge, contact, hours]) { c.dispose(); }
  }

  Future<void> _confirmDelete(String message, Future<void> Function() action) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm action'),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete / reset')),
      ],
    ));
    if (ok == true) await action();
  }
}
