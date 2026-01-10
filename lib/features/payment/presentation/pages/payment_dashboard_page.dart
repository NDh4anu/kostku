import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/theme/app_theme.dart';
import 'package:kostku/core/utils/currency_utils.dart';
import 'package:kostku/features/payment/providers/payment_provider.dart';
import 'package:kostku/features/payment/presentation/pages/add_payment_page.dart';
import 'package:kostku/features/payment/presentation/pages/payment_detail_page.dart';
import 'package:kostku/features/payment/services/payment_export_service.dart';

class PaymentDashboardPage extends ConsumerWidget {
  const PaymentDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentNotifierProvider);
    final statisticsAsync = ref.watch(paymentStatisticsProvider);
    final outstandingAsync = ref.watch(outstandingPaymentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              final payments = ref.read(paymentNotifierProvider).value;
              if (payments != null && payments.isNotEmpty) {
                try {
                  await PaymentExportService.exportToCSV(payments);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Laporan berhasil diexport ke CSV'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal export laporan: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tidak ada data untuk diexport')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.assessment),
            onPressed: () {
              // TODO: Navigate to analytics page
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Analytics - Coming soon')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payment Statistics
            statisticsAsync.when(
              data: (stats) => Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Lunas',
                        value: '${stats['paid']}',
                        color: AppTheme.paymentPaid,
                        icon: Icons.check_circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: 'Pending',
                        value: '${stats['pending']}',
                        color: AppTheme.paymentPending,
                        icon: Icons.schedule,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: 'Terlambat',
                        value: '${stats['overdue']}',
                        color: AppTheme.paymentOverdue,
                        icon: Icons.warning,
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // Outstanding Payments
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pembayaran Tertunda',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: View all
                    },
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
            ),
            outstandingAsync.when(
              data: (payments) {
                if (payments.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 60,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Semua pembayaran lunas!',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: payments.length > 5 ? 5 : payments.length,
                  itemBuilder: (context, index) {
                    final payment = payments[index];
                    return _OutstandingPaymentCard(payment: payment);
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // Recent Payments
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pembayaran Terbaru',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: View all
                    },
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
            ),
            paymentsAsync.when(
              data: (payments) {
                if (payments.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_outlined,
                            size: 60,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada pembayaran',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: payments.length > 10 ? 10 : payments.length,
                  itemBuilder: (context, index) {
                    final payment = payments[index];
                    return _PaymentListItem(payment: payment);
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddPaymentPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutstandingPaymentCard extends StatelessWidget {
  final Map<String, dynamic> payment;

  const _OutstandingPaymentCard({required this.payment});

  @override
  Widget build(BuildContext context) {
    final status = payment['status'] as String;
    final color = status == 'overdue' ? AppTheme.paymentOverdue : AppTheme.paymentPending;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.warning_amber, color: color),
        ),
        title: Text(
          payment['tenant_name'] as String? ?? 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Kamar ${payment['room_number']} • ${payment['month']}'),
        trailing: Text(
          CurrencyUtils.formatCurrency((payment['amount'] as num).toDouble()),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _PaymentListItem extends StatelessWidget {
  final dynamic payment;

  const _PaymentListItem({required this.payment});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'paid':
        return AppTheme.paymentPaid;
      case 'pending':
        return AppTheme.paymentPending;
      case 'overdue':
        return AppTheme.paymentOverdue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'Lunas';
      case 'pending':
        return 'Pending';
      case 'overdue':
        return 'Terlambat';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PaymentDetailPage(payment: payment),
            ),
          );
        },
        title: Text(
          payment.month,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          payment.paidDate != null
              ? 'Dibayar: ${payment.paidDate!.day}/${payment.paidDate!.month}/${payment.paidDate!.year}'
              : 'Belum dibayar',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyUtils.formatCurrency(payment.amount),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor(payment.status),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getStatusText(payment.status),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
