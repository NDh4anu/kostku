class AnalyticsSummary {
  final int totalRooms;
  final int occupiedRooms;
  final int vacantRooms;
  final int totalTenants;
  final int activeTenants;
  final double totalRevenue;
  final double monthlyRevenue;
  final int pendingPayments;
  final int overduePayments;
  final double occupancyRate;

  AnalyticsSummary({
    required this.totalRooms,
    required this.occupiedRooms,
    required this.vacantRooms,
    required this.totalTenants,
    required this.activeTenants,
    required this.totalRevenue,
    required this.monthlyRevenue,
    required this.pendingPayments,
    required this.overduePayments,
    required this.occupancyRate,
  });
}

class OverduePayment {
  final int paymentId;
  final int tenantId;
  final String tenantName;
  final String month;
  final double amount;
  final int daysOverdue;

  OverduePayment({
    required this.paymentId,
    required this.tenantId,
    required this.tenantName,
    required this.month,
    required this.amount,
    required this.daysOverdue,
  });
}
