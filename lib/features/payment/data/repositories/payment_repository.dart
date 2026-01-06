import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:kostku/core/database/database_helper.dart';
import 'package:kostku/core/database/web_payment_storage.dart';
import 'package:kostku/features/payment/data/models/payment.dart';

class PaymentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final WebPaymentStorage _webStorage = WebPaymentStorage.instance;

  Future<int> createPayment(Payment payment) async {
    if (kIsWeb) return _webStorage.createPayment(payment);
    final db = await _dbHelper.database;
    return await db.insert('payments', payment.toMap());
  }

  Future<List<Payment>> getAllPayments() async {
    if (kIsWeb) return _webStorage.getAllPayments();
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payments',
      orderBy: 'month DESC, created_at DESC',
    );
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  Future<List<Payment>> getPaymentsByTenantId(int tenantId) async {
    if (kIsWeb) return _webStorage.getPaymentsByTenantId(tenantId);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payments',
      where: 'tenant_id = ?',
      whereArgs: [tenantId],
      orderBy: 'month DESC',
    );
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  Future<List<Payment>> getPaymentsByMonth(String month) async {
    if (kIsWeb) return _webStorage.getPaymentsByMonth(month);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payments',
      where: 'month = ?',
      whereArgs: [month],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  Future<List<Payment>> getPaymentsByStatus(String status) async {
    if (kIsWeb) {
      return status == 'pending' 
          ? _webStorage.getPendingPayments()
          : _webStorage.getAllPayments().where((p) => p.status == status).toList();
    }
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payments',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'month DESC',
    );
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  Future<Payment?> getPaymentById(int id) async {
    if (kIsWeb) return _webStorage.getPaymentById(id);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Payment.fromMap(maps.first);
  }

  Future<int> updatePayment(Payment payment) async {
    if (kIsWeb) return _webStorage.updatePayment(payment);
    final db = await _dbHelper.database;
    return await db.update(
      'payments',
      payment.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [payment.id],
    );
  }

  Future<int> deletePayment(int id) async {
    if (kIsWeb) return _webStorage.deletePayment(id);
    final db = await _dbHelper.database;
    return await db.delete(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getTotalRevenueByMonth(String month) async {
    if (kIsWeb) return _webStorage.getMonthlyIncome(month);
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM payments WHERE month = ? AND status = ?',
      [month, 'paid'],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<Map<String, int>> getPaymentStatistics() async {
    if (kIsWeb) {
      final all = _webStorage.getAllPayments();
      return {
        'paid': all.where((p) => p.status == 'paid').length,
        'pending': all.where((p) => p.status == 'pending').length,
        'overdue': all.where((p) => p.status == 'overdue').length,
      };
    }
    final db = await _dbHelper.database;
    final paid = await db.rawQuery(
      'SELECT COUNT(*) as count FROM payments WHERE status = ?',
      ['paid'],
    );
    final pending = await db.rawQuery(
      'SELECT COUNT(*) as count FROM payments WHERE status = ?',
      ['pending'],
    );
    final overdue = await db.rawQuery(
      'SELECT COUNT(*) as count FROM payments WHERE status = ?',
      ['overdue'],
    );
    
    return {
      'paid': (paid.first['count'] as int?) ?? 0,
      'pending': (pending.first['count'] as int?) ?? 0,
      'overdue': (overdue.first['count'] as int?) ?? 0,
    };
  }

  Future<List<Map<String, dynamic>>> getMonthlyRevenue(int months) async {
    if (kIsWeb) return [];
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT month, SUM(amount) as revenue
      FROM payments
      WHERE status = 'paid'
      GROUP BY month
      ORDER BY month DESC
      LIMIT ?
    ''', [months]);
    return result;
  }

  Future<List<Map<String, dynamic>>> getOutstandingPayments() async {
    if (kIsWeb) return [];
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT p.*, t.name as tenant_name, r.number as room_number
      FROM payments p
      JOIN tenants t ON p.tenant_id = t.id
      JOIN rooms r ON t.room_id = r.id
      WHERE p.status IN ('pending', 'overdue')
      ORDER BY p.month DESC
    ''');
    return result;
  }
}
