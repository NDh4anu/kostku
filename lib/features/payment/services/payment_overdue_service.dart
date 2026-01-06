import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/features/payment/providers/payment_provider.dart';
import 'package:kostku/features/payment/data/models/payment.dart';

class PaymentOverdueService {
  final Ref ref;

  PaymentOverdueService(this.ref);

  Future<void> checkAndUpdateOverduePayments() async {
    final paymentsAsync = ref.read(paymentNotifierProvider);
    
    await paymentsAsync.whenData((payments) async {
      final now = DateTime.now();
      
      for (final payment in payments.where((p) => p.status == 'pending')) {
        final monthParts = payment.month.split('-');
        if (monthParts.length == 2) {
          final year = int.parse(monthParts[0]);
          final month = int.parse(monthParts[1]);
          final dueDate = DateTime(year, month + 1, 5);
          
          if (now.isAfter(dueDate)) {
            final updatedPayment = payment.copyWith(status: 'overdue');
            await ref.read(paymentNotifierProvider.notifier).updatePayment(updatedPayment);
          }
        }
      }
    });
  }
}

final paymentOverdueServiceProvider = Provider((ref) => PaymentOverdueService(ref));
