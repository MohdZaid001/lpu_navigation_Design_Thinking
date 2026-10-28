import 'package:flutter/material.dart';
import '../models/building.dart';

class BuildingCard extends StatelessWidget {
  const BuildingCard({super.key, required this.building, required this.onTap});
  final CampusBuilding building;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(color: const Color(0xFFEAF0FF), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.apartment_rounded, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(building.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('${building.blockNumber} · ${building.floors.length} floor(s)', style: Theme.of(context).textTheme.bodySmall),
          ])),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF687080)),
        ]),
      ),
    ),
  );
}
