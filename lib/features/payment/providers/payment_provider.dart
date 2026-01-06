import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/features/payment/data/models/payment.dart';
import 'package:kostku/features/payment/data/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository();
});

final paymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getAllPayments();
});

final paymentsByTenantProvider = FutureProvider.family<List<Payment>, int>((ref, tenantId) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getPaymentsByTenantId(tenantId);
});

final paymentsByMonthProvider = FutureProvider.family<List<Payment>, String>((ref, month) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getPaymentsByMonth(month);
});

final paymentsByStatusProvider = FutureProvider.family<List<Payment>, String>((ref, status) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getPaymentsByStatus(status);
});

final paymentStatisticsProvider = Provider<AsyncValue<Map<String, int>>>((ref) {
  final paymentsAsync = ref.watch(paymentNotifierProvider);
  
  return paymentsAsync.when(
    data: (payments) {
      final now = DateTime.now();
      final stats = {
        'paid': payments.where((p) => p.status == 'paid').length,
        'pending': payments.where((p) => p.status == 'pending').length,
        'overdue': payments.where((p) {
          if (p.status == 'paid') return false;
          // Parse month (format: YYYY-MM) and add 10 days as due date
          final parts = p.month.split('-');
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final dueDate = DateTime(year, month, 10); // Due on 10th of the month
          return dueDate.isBefore(now);
        }).length,
      };
      return AsyncValue.data(stats);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

final monthlyRevenueProvider = FutureProvider.family<List<Map<String, dynamic>>, int>((ref, months) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getMonthlyRevenue(months);
});

final outstandingPaymentsProvider = Provider<AsyncValue<List<Map<String, dynamic>>>>((ref) {
  final paymentsAsync = ref.watch(paymentNotifierProvider);
  
  return paymentsAsync.whenData((payments) {
    final now = DateTime.now();
    final outstanding = payments
        .where((p) {
          if (p.status == 'paid') return false;
          // Parse month (format: YYYY-MM) and add 10 days as due date
          final parts = p.month.split('-');
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final dueDate = DateTime(year, month, 10);
          return dueDate.isBefore(now);
        })
        .map((p) {
          final parts = p.month.split('-');
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final dueDate = DateTime(year, month, 10);
          return {
            'payment': p,
            'daysOverdue': now.difference(dueDate).inDays,
          };
        })
        .toList()
      ..sort((a, b) => (b['daysOverdue'] as int).compareTo(a['daysOverdue'] as int));
    
    return outstanding;
  });
});

class PaymentNotifier extends StateNotifier<AsyncValue<List<Payment>>> {
  final PaymentRepository repository;

  PaymentNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadPayments();
  }

  Future<void> loadPayments() async {
    state = const AsyncValue.loading();
    try {
      final payments = await repository.getAllPayments();
      state = AsyncValue.data(payments);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addPayment(Payment payment) async {
    await repository.createPayment(payment);
    await loadPayments();
  }

  Future<void> updatePayment(Payment payment) async {
    await repository.updatePayment(payment);
    await loadPayments();
  }

  Future<void> deletePayment(int id) async {
    await repository.deletePayment(id);
    await loadPayments();
  }
}

final paymentNotifierProvider = StateNotifierProvider<PaymentNotifier, AsyncValue<List<Payment>>>((ref) {
  final repository = ref.watch(paymentRepositoryProvider);
  return PaymentNotifier(repository);
});
