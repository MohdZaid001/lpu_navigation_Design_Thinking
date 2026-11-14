import 'room.dart';

class CampusFloor {
  CampusFloor({required this.id, required this.name, required this.picLink, List<CampusRoom>? rooms})
      : rooms = rooms ?? [];

  String id;
  String name;
  String picLink;
  List<CampusRoom> rooms;

  factory CampusFloor.fromJson(Map<String, dynamic> json) => CampusFloor(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? 'Floor',
    picLink: json['pic']?.toString() ?? '',
    rooms: (json['rooms'] as List? ?? [])
      .whereType<Map>()
      .map((e) => CampusRoom.fromJson(Map<String, dynamic>.from(e))).toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'pic': picLink, 'rooms': rooms.map((e) => e.toJson()).toList(),
  };
}
