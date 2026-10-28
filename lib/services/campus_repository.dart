import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/campus.dart';
import '../models/building.dart';
import '../models/floor.dart';
import '../models/room.dart';

class CampusRepository {
  static const _storageKey = 'lpu_navigator_campus_v1';
  late SharedPreferences _prefs;
  late Campus campus;
  final List<void Function()> _listeners = [];

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs.getString(_storageKey);
    if (saved != null) {
      try {
        campus = Campus.fromJson(jsonDecode(saved) as Map<String, dynamic>);
        return;
      } catch (_) {
        // A corrupt local record falls back to the bundled seed.
      }
    }
    final raw = await rootBundle.loadString('assets/campus.json');
    campus = Campus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    await _save(notify: false);
  }

  void addListener(void Function() listener) => _listeners.add(listener);
  void removeListener(void Function() listener) => _listeners.remove(listener);
  void notifyListeners() {
    for (final listener in List<void Function()>.from(_listeners)) {
      listener();
    }
  }

  Future<void> _save({bool notify = true}) async {
    await _prefs.setString(_storageKey, jsonEncode(campus.toJson()));
    if (notify) notifyListeners();
  }

  Future<void> saveCampusSettings({required String name, required String subtitle}) async {
    campus.name = name.trim().isEmpty ? 'Campus' : name.trim();
    campus.subtitle = subtitle.trim();
    await _save();
  }

  Future<void> addBuilding(CampusBuilding building) async {
    campus.buildings.add(building);
    await _save();
  }

  Future<void> updateBuilding(CampusBuilding building) async {
    final index = campus.buildings.indexWhere((b) => b.id == building.id);
    if (index >= 0) {
      campus.buildings[index] = building;
      await _save();
    }
  }

  Future<void> deleteBuilding(String id) async {
    campus.buildings.removeWhere((b) => b.id == id);
    await _save();
  }

  Future<void> addFloor(String buildingId, CampusFloor floor) async {
    final building = findBuilding(buildingId);
    if (building == null) return;
    building.floors.add(floor);
    await _save();
  }

  Future<void> addRoom(String buildingId, String floorId, CampusRoom room) async {
    final building = findBuilding(buildingId);
    if (building == null) return;
    final floors = building.floors.where((f) => f.id == floorId);
    final floor = floors.isEmpty ? null : floors.first;
    if (floor == null) return;
    floor.rooms.add(room);
    await _save();
  }

  Future<void> updateRoom(String buildingId, String floorId, CampusRoom room) async {
    final building = findBuilding(buildingId);
    if (building == null) return;
    final floors = building.floors.where((f) => f.id == floorId);
    final floor = floors.isEmpty ? null : floors.first;
    if (floor == null) return;
    final index = floor.rooms.indexWhere((r) => r.id == room.id);
    if (index >= 0) {
      floor.rooms[index] = room;
      await _save();
    }
  }

  Future<void> deleteRoom(String buildingId, String floorId, String roomId) async {
    final building = findBuilding(buildingId);
    if (building == null) return;
    final floors = building.floors.where((f) => f.id == floorId);
    final floor = floors.isEmpty ? null : floors.first;
    if (floor == null) return;
    floor.rooms.removeWhere((r) => r.id == roomId);
    await _save();
  }

  CampusBuilding? findBuilding(String id) {
    for (final building in campus.buildings) {
      if (building.id == id) return building;
    }
    return null;
  }

  Future<void> resetToBundledDemo() async {
    await _prefs.remove(_storageKey);
    final raw = await rootBundle.loadString('assets/campus.json');
    campus = Campus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    await _save();
  }
}
