import 'floor.dart';

class CampusBuilding {
  CampusBuilding({
    required this.id,
    required this.name,
    required this.blockNumber,
    this.description = '',
    this.category = 'General',
    required this.picLink,
    this.mapX = 0.5,
    this.mapY = 0.5,
    List<String>? facilities,
    List<CampusFloor>? floors,
  }) : facilities = facilities ?? [],
       floors = floors ?? [CampusFloor(id: 'ground', name: 'Ground Floor', picLink: '')];

  String id;
  String name;
  String blockNumber;
  String description;
  String category;
  String picLink;
  double mapX;
  double mapY;
  List<String> facilities;
  List<CampusFloor> floors;

  factory CampusBuilding.fromJson(Map<String, dynamic> json) => CampusBuilding(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? 'Untitled building',
    blockNumber: json['blockNumber']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    category: json['category']?.toString() ?? 'General',
    picLink: json['pic']?.toString() ?? '',
    mapX: (json['mapX'] as num?)?.toDouble() ?? 0.5,
    mapY: (json['mapY'] as num?)?.toDouble() ?? 0.5,
    facilities: (json['facilities'] as List? ?? []).map((e) => e.toString()).toList(),
    floors: (json['floors'] as List? ?? [])
      .whereType<Map>()
      .map((e) => CampusFloor.fromJson(Map<String, dynamic>.from(e))).toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'blockNumber': blockNumber,
    'description': description, 'category': category,
    'mapX': mapX, 'mapY': mapY, 'facilities': facilities,
    'pic': picLink,
    'floors': floors.map((e) => e.toJson()).toList(),
  };
}
