import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:kostku/core/database/database_helper.dart';
import 'package:kostku/core/database/web_tenant_storage.dart';
import 'package:kostku/features/tenant/data/models/tenant.dart';

class TenantRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final WebTenantStorage _webStorage = WebTenantStorage.instance;

  Future<int> createTenant(Tenant tenant) async {
    if (kIsWeb) return _webStorage.createTenant(tenant);
    final db = await _dbHelper.database;
    return await db.insert('tenants', tenant.toMap());
  }

  Future<List<Tenant>> getAllTenants() async {
    if (kIsWeb) return _webStorage.getAllTenants();
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tenants',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Tenant.fromMap(maps[i]));
  }

  Future<List<Tenant>> getActiveTenants() async {
    if (kIsWeb) return _webStorage.getActiveTenants();
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tenants',
      where: 'check_out_date IS NULL',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Tenant.fromMap(maps[i]));
  }

  Future<Tenant?> getTenantById(int id) async {
    if (kIsWeb) return _webStorage.getTenantById(id);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tenants',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Tenant.fromMap(maps.first);
  }

  Future<Tenant?> getTenantByRoomId(int roomId) async {
    if (kIsWeb) return _webStorage.getTenantByRoomId(roomId);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tenants',
      where: 'room_id = ? AND check_out_date IS NULL',
      whereArgs: [roomId],
    );
    if (maps.isEmpty) return null;
    return Tenant.fromMap(maps.first);
  }

  Future<int> updateTenant(Tenant tenant) async {
    if (kIsWeb) return _webStorage.updateTenant(tenant);
    final db = await _dbHelper.database;
    return await db.update(
      'tenants',
      tenant.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [tenant.id],
    );
  }

  Future<int> deleteTenant(int id) async {
    if (kIsWeb) return _webStorage.deleteTenant(id);
    final db = await _dbHelper.database;
    return await db.delete(
      'tenants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Tenant>> getTenantsWithExpiringContracts(int days) async {
    if (kIsWeb) return _webStorage.getTenantsWithExpiringContracts(days);
    final db = await _dbHelper.database;
    final targetDate = DateTime.now().add(Duration(days: days));
    final List<Map<String, dynamic>> maps = await db.query(
      'tenants',
      where: 'check_out_date IS NULL AND contract_end_date <= ? AND contract_end_date >= ?',
      whereArgs: [targetDate.toIso8601String(), DateTime.now().toIso8601String()],
      orderBy: 'contract_end_date ASC',
    );
    return List.generate(maps.length, (i) => Tenant.fromMap(maps[i]));
  }

  Future<Map<String, dynamic>> getTenantWithRoom(int tenantId) async {
    if (kIsWeb) return _webStorage.getTenantWithRoom(tenantId);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT t.*, r.number as room_number, r.type as room_type
      FROM tenants t
      LEFT JOIN rooms r ON t.room_id = r.id
      WHERE t.id = ?
    ''', [tenantId]);
    
    if (result.isEmpty) return {};
    return result.first;
  }
}
