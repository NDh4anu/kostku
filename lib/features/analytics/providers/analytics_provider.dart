import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/features/analytics/data/models/analytics_summary.dart';
import 'package:kostku/features/property/providers/property_provider.dart';
import 'package:kostku/features/tenant/providers/tenant_provider.dart';
import 'package:kostku/features/payment/providers/payment_provider.dart';

final analyticsProvider = Provider<AsyncValue<AnalyticsSummary>>((ref) {
  final roomsAsync = ref.watch(roomNotifierProvider);
  final tenantsAsync = ref.watch(tenantNotifierProvider);
  final paymentsAsync = ref.watch(paymentNotifierProvider);

  return roomsAsync.whenData((rooms) {
    return tenantsAsync.whenData((tenants) {
      return paymentsAsync.whenData((payments) {
        final totalRooms = rooms.length;
        final occupiedRooms = rooms.where((r) => r.status == 'occupied').length;
        final vacantRooms = rooms.where((r) => r.status == 'available').length;
        
        final totalTenants = tenants.length;
        final activeTenants = tenants.where((t) => t.isActive).length;
        
        final totalRevenue = payments
            .where((p) => p.status == 'paid')
            .fold(0.0, (sum, p) => sum + p.amount);
        
        final now = DateTime.now();
        final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
        final monthlyRevenue = payments
            .where((p) => p.status == 'paid' && p.month == currentMonth)
            .fold(0.0, (sum, p) => sum + p.amount);
        
        final pendingPayments = payments.where((p) => p.status == 'pending').length;
        final overduePayments = payments.where((p) => p.status == 'overdue').length;
        
        final occupancyRate = totalRooms > 0 ? (occupiedRooms / totalRooms) * 100 : 0.0;

        return AnalyticsSummary(
          totalRooms: totalRooms,
          occupiedRooms: occupiedRooms,
          vacantRooms: vacantRooms,
          totalTenants: totalTenants,
          activeTenants: activeTenants,
          totalRevenue: totalRevenue,
          monthlyRevenue: monthlyRevenue,
          pendingPayments: pendingPayments,
          overduePayments: overduePayments,
          occupancyRate: occupancyRate,
        );
      }).value!;
    }).value!;
  });
});

final overduePaymentsProvider = Provider<AsyncValue<List<OverduePayment>>>((ref) {
  final paymentsAsync = ref.watch(paymentNotifierProvider);
  final tenantsAsync = ref.watch(tenantNotifierProvider);

  return paymentsAsync.whenData((payments) {
    return tenantsAsync.whenData((tenants) {
      final now = DateTime.now();
      final overdueList = <OverduePayment>[];

      for (final payment in payments.where((p) => p.status == 'pending' || p.status == 'overdue')) {
        final monthParts = payment.month.split('-');
        if (monthParts.length == 2) {
          final year = int.parse(monthParts[0]);
          final month = int.parse(monthParts[1]);
          final dueDate = DateTime(year, month + 1, 5);
          
          if (now.isAfter(dueDate)) {
            final daysOverdue = now.difference(dueDate).inDays;
            final tenant = tenants.firstWhere((t) => t.id == payment.tenantId);
            
            overdueList.add(OverduePayment(
              paymentId: payment.id!,
              tenantId: payment.tenantId,
              tenantName: tenant.name,
              month: payment.month,
              amount: payment.amount,
              daysOverdue: daysOverdue,
            ));
          }
        }
      }

      return overdueList;
    }).value!;
  });
});
