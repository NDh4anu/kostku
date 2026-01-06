import 'package:kostku/features/payment/data/models/payment.dart';

/// In-memory storage for payment data on web platform
class WebPaymentStorage {
  static final WebPaymentStorage instance = WebPaymentStorage._();
  WebPaymentStorage._();

  final List<Payment> _payments = [];
  int _paymentIdCounter = 1;

  // Payment operations
  int createPayment(Payment payment) {
    final newPayment = payment.copyWith(id: _paymentIdCounter++);
    _payments.add(newPayment);
    return newPayment.id!;
  }

  List<Payment> getAllPayments() {
    // Sort by month DESC, created_at DESC
    final sorted = List<Payment>.from(_payments);
    sorted.sort((a, b) {
      final monthCompare = b.month.compareTo(a.month);
      if (monthCompare != 0) return monthCompare;
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  List<Payment> getPaymentsByTenantId(int tenantId) {
    return _payments
        .where((p) => p.tenantId == tenantId)
        .toList()
      ..sort((a, b) => b.month.compareTo(a.month));
  }

  List<Payment> getPaymentsByMonth(String month) {
    return _payments
        .where((p) => p.month == month)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<Payment> getPendingPayments() {
    return _payments
        .where((p) => p.status == 'pending')
        .toList()
      ..sort((a, b) => a.month.compareTo(b.month));
  }

  Payment? getPaymentById(int id) {
    try {
      return _payments.firstWhere((payment) => payment.id == id);
    } catch (e) {
      return null;
    }
  }

  int updatePayment(Payment payment) {
    final index = _payments.indexWhere((p) => p.id == payment.id);
    if (index != -1) {
      _payments[index] = payment;
      return 1;
    }
    return 0;
  }

  int deletePayment(int id) {
    final initialLength = _payments.length;
    _payments.removeWhere((payment) => payment.id == id);
    return initialLength - _payments.length;
  }

  double getTotalIncome() {
    return _payments
        .where((p) => p.status == 'paid')
        .fold(0, (sum, p) => sum + p.amount);
  }

  double getMonthlyIncome(String month) {
    return _payments
        .where((p) => p.month == month && p.status == 'paid')
        .fold(0, (sum, p) => sum + p.amount);
  }

  Map<String, double> getIncomeByMonth() {
    final Map<String, double> incomeMap = {};
    for (var payment in _payments.where((p) => p.status == 'paid')) {
      incomeMap[payment.month] = (incomeMap[payment.month] ?? 0) + payment.amount;
    }
    return incomeMap;
  }

  // Clear all data (for testing)
  void clear() {
    _payments.clear();
    _paymentIdCounter = 1;
  }
}
