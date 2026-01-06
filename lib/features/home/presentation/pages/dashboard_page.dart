import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/widgets/alert_card.dart';
import 'package:kostku/features/property/data/models/room.dart';
import 'package:kostku/features/property/providers/property_provider.dart';
import 'package:kostku/features/tenant/data/models/tenant.dart';
import 'package:kostku/features/tenant/providers/tenant_provider.dart';
import 'package:kostku/features/tenant/presentation/pages/tenant_detail_page.dart';
import 'package:kostku/features/payment/data/models/payment.dart';
import 'package:kostku/features/payment/providers/payment_provider.dart';
import 'package:kostku/features/payment/services/payment_overdue_service.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paymentOverdueServiceProvider).checkAndUpdateOverduePayments();
    });
  }

  int _calculateDaysUntilExpiry(DateTime contractEndDate) {
    return contractEndDate.difference(DateTime.now()).inDays;
  }

  AlertType _getAlertType(int daysLeft) {
    if (daysLeft < 7) return AlertType.critical;
    if (daysLeft < 30) return AlertType.warning;
    return AlertType.info;
  }

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(roomNotifierProvider);
    final tenantsAsync = ref.watch(tenantNotifierProvider);
    final paymentsAsync = ref.watch(paymentNotifierProvider);
    final expiringContracts30 = ref.watch(expiringContractsProvider(30));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(paymentOverdueServiceProvider).checkAndUpdateOverduePayments();
          ref.invalidate(roomNotifierProvider);
          ref.invalidate(tenantNotifierProvider);
          ref.invalidate(paymentNotifierProvider);
          ref.invalidate(expiringContractsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Statistics Cards
              _buildStatisticsSection(
                roomsAsync,
                tenantsAsync,
                paymentsAsync,
              ),
              const SizedBox(height: 24),

              // Contract Expiry Alerts
              expiringContracts30.when(
                data: (expiring) {
                  if (expiring.isEmpty) return const SizedBox.shrink();
                  return _buildContractExpirySection(context, expiring);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsSection(
    AsyncValue<List<Room>> roomsAsync,
    AsyncValue<List<Tenant>> tenantsAsync,
    AsyncValue<List<Payment>> paymentsAsync,
  ) {
    return roomsAsync.when(
      data: (rooms) {
        return tenantsAsync.when(
          data: (tenants) {
            return paymentsAsync.when(
              data: (payments) {
                final occupiedRooms = rooms.where((r) => r.status == 'occupied').length;
                final activeTenants = tenants.where((t) => t.checkOutDate == null).length;
                final totalPayments = payments.fold<double>(
                  0.0,
                  (sum, p) => sum + p.amount,
                );

                return Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Kamar',
                        '${rooms.length}',
                        Icons.home_work,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Terisi',
                        '$occupiedRooms',
                        Icons.people,
                        Colors.green,
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Error loading stats'),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Text('Error loading tenants'),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Text('Error loading rooms'),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContractExpirySection(BuildContext context, List<Tenant> expiringTenants) {
    // Separate critical and warning
    final critical = expiringTenants.where((t) {
      final days = _calculateDaysUntilExpiry(t.contractEndDate!);
      return days < 7;
    }).toList();

    final warning = expiringTenants.where((t) {
      final days = _calculateDaysUntilExpiry(t.contractEndDate!);
      return days >= 7 && days < 30;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            const Text(
              'Peringatan Kontrak',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${expiringTenants.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Critical alerts
        if (critical.isNotEmpty) ...[
          ...critical.map((tenant) {
            final daysLeft = _calculateDaysUntilExpiry(tenant.contractEndDate!);
            return AlertCard(
              title: tenant.name,
              subtitle: 'Kontrak berakhir dalam $daysLeft hari',
              type: AlertType.critical,
              icon: Icons.emergency,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TenantDetailPage(tenant: tenant),
                  ),
                );
              },
            );
          }),
        ],

        // Warning alerts
        if (warning.isNotEmpty) ...[
          ...warning.map((tenant) {
            final daysLeft = _calculateDaysUntilExpiry(tenant.contractEndDate!);
            return AlertCard(
              title: tenant.name,
              subtitle: 'Kontrak berakhir dalam $daysLeft hari',
              type: AlertType.warning,
              icon: Icons.schedule,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TenantDetailPage(tenant: tenant),
                  ),
                );
              },
            );
          }),
        ],
      ],
    );
  }
}
