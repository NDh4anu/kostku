import 'package:kostku/features/property/data/models/room.dart';
import 'package:kostku/features/property/data/models/inspection.dart';

/// In-memory storage for web platform (since SQLite doesn't work on web)
class WebPropertyStorage {
  static final WebPropertyStorage instance = WebPropertyStorage._();
  WebPropertyStorage._();

  final List<Room> _rooms = [];
  final List<Inspection> _inspections = [];
  int _roomIdCounter = 1;
  int _inspectionIdCounter = 1;

  // Room operations
  int createRoom(Room room) {
    final newRoom = room.copyWith(id: _roomIdCounter++);
    _rooms.add(newRoom);
    return newRoom.id!;
  }

  List<Room> getAllRooms() {
    return List.from(_rooms);
  }

  Room? getRoomById(int id) {
    try {
      return _rooms.firstWhere((room) => room.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Room> getRoomsByStatus(String status) {
    return _rooms.where((room) => room.status == status).toList();
  }

  int updateRoom(Room room) {
    final index = _rooms.indexWhere((r) => r.id == room.id);
    if (index != -1) {
      _rooms[index] = room;
      return 1;
    }
    return 0;
  }

  int deleteRoom(int id) {
    final initialLength = _rooms.length;
    _rooms.removeWhere((room) => room.id == id);
    return initialLength - _rooms.length;
  }

  Map<String, int> getRoomStatistics() {
    return {
      'total': _rooms.length,
      'available': _rooms.where((r) => r.status == 'available').length,
      'occupied': _rooms.where((r) => r.status == 'occupied').length,
      'maintenance': _rooms.where((r) => r.status == 'maintenance').length,
    };
  }

  // Inspection operations
  int createInspection(Inspection inspection) {
    final newInspection = inspection.copyWith(id: _inspectionIdCounter++);
    _inspections.add(newInspection);
    return newInspection.id!;
  }

  List<Inspection> getInspectionsByRoomId(int roomId) {
    return _inspections.where((i) => i.roomId == roomId).toList();
  }

  Inspection? getLatestInspection(int roomId) {
    final roomInspections = getInspectionsByRoomId(roomId);
    if (roomInspections.isEmpty) return null;
    roomInspections.sort((a, b) => b.date.compareTo(a.date));
    return roomInspections.first;
  }

  // Clear all data (for testing)
  void clear() {
    _rooms.clear();
    _inspections.clear();
    _roomIdCounter = 1;
    _inspectionIdCounter = 1;
  }
}
