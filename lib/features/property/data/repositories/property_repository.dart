import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:kostku/core/database/database_helper.dart';
import 'package:kostku/core/database/web_property_storage.dart';
import 'package:kostku/features/property/data/models/room.dart';
import 'package:kostku/features/property/data/models/inspection.dart';

class PropertyRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final WebPropertyStorage _webStorage = WebPropertyStorage.instance;

  // Room CRUD Operations
  Future<int> createRoom(Room room) async {
    if (kIsWeb) return _webStorage.createRoom(room);
    final db = await _dbHelper.database;
    return await db.insert('rooms', room.toMap());
  }

  Future<List<Room>> getAllRooms() async {
    if (kIsWeb) return _webStorage.getAllRooms();
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'rooms',
      orderBy: 'number ASC',
    );
    return List.generate(maps.length, (i) => Room.fromMap(maps[i]));
  }

  Future<Room?> getRoomById(int id) async {
    if (kIsWeb) return _webStorage.getRoomById(id);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'rooms',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Room.fromMap(maps.first);
  }

  Future<List<Room>> getRoomsByStatus(String status) async {
    if (kIsWeb) return _webStorage.getRoomsByStatus(status);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'rooms',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'number ASC',
    );
    return List.generate(maps.length, (i) => Room.fromMap(maps[i]));
  }

  Future<int> updateRoom(Room room) async {
    if (kIsWeb) return _webStorage.updateRoom(room);
    final db = await _dbHelper.database;
    return await db.update(
      'rooms',
      room.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [room.id],
    );
  }

  Future<int> deleteRoom(int id) async {
    if (kIsWeb) return _webStorage.deleteRoom(id);
    final db = await _dbHelper.database;
    return await db.delete(
      'rooms',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Inspection Operations
  Future<int> createInspection(Inspection inspection) async {
    if (kIsWeb) return _webStorage.createInspection(inspection);
    final db = await _dbHelper.database;
    return await db.insert('inspections', inspection.toMap());
  }

  Future<List<Inspection>> getInspectionsByRoomId(int roomId) async {
    if (kIsWeb) return _webStorage.getInspectionsByRoomId(roomId);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'inspections',
      where: 'room_id = ?',
      whereArgs: [roomId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Inspection.fromMap(maps[i]));
  }

  Future<Inspection?> getLatestInspection(int roomId) async {
    if (kIsWeb) return _webStorage.getLatestInspection(roomId);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'inspections',
      where: 'room_id = ?',
      whereArgs: [roomId],
      orderBy: 'date DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Inspection.fromMap(maps.first);
  }

  // Statistics
  Future<Map<String, int>> getRoomStatistics() async {
    if (kIsWeb) return _webStorage.getRoomStatistics();
    final db = await _dbHelper.database;
    final total = await db.rawQuery('SELECT COUNT(*) as count FROM rooms');
    final available = await db.rawQuery(
      'SELECT COUNT(*) as count FROM rooms WHERE status = ?',
      ['available'],
    );
    final occupied = await db.rawQuery(
      'SELECT COUNT(*) as count FROM rooms WHERE status = ?',
      ['occupied'],
    );
    final maintenance = await db.rawQuery(
      'SELECT COUNT(*) as count FROM rooms WHERE status = ?',
      ['maintenance'],
    );

    return {
      'total': total.first['count'] as int,
      'available': available.first['count'] as int,
      'occupied': occupied.first['count'] as int,
      'maintenance': maintenance.first['count'] as int,
    };
  }
}
