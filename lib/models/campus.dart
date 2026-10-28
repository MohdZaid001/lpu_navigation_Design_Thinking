import 'building.dart';

class Campus {
  Campus({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.accentColor = '#2563EB',
    List<CampusBuilding>? buildings,
  }) : buildings = buildings ?? [];

  String id;
  String name;
  String subtitle;
  String accentColor;
  List<CampusBuilding> buildings;

  factory Campus.fromJson(Map<String, dynamic> json) => Campus(
    id: json['id']?.toString() ?? 'campus',
    name: json['name']?.toString() ?? 'Campus',
    subtitle: json['subtitle']?.toString() ?? '',
    accentColor: json['accentColor']?.toString() ?? '#2563EB',
    buildings: (json['buildings'] as List? ?? [])
      .whereType<Map>()
      .map((e) => CampusBuilding.fromJson(Map<String, dynamic>.from(e))).toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'subtitle': subtitle,
    'accentColor': accentColor,
    'buildings': buildings.map((e) => e.toJson()).toList(),
  };
}
