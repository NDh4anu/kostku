import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/theme/app_theme.dart';
import 'package:kostku/features/tenant/providers/tenant_provider.dart';
import 'package:kostku/features/tenant/data/models/tenant.dart';
import 'package:kostku/features/tenant/presentation/pages/add_tenant_page.dart';
import 'package:kostku/features/tenant/presentation/pages/tenant_detail_page.dart';
import 'package:url_launcher/url_launcher.dart';

class TenantListPage extends ConsumerWidget {
  const TenantListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantsAsync = ref.watch(tenantNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
      ),
      body: tenantsAsync.when(
        data: (tenants) {
          if (tenants.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada penyewa',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap tombol + untuk menambah penyewa',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            );
          }

          // Separate active and inactive tenants
          final activeTenants = tenants.where((t) => t.isActive).toList();
          final inactiveTenants = tenants.where((t) => !t.isActive).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (activeTenants.isNotEmpty) ...[
                Text(
                  'Penyewa Aktif (${activeTenants.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...activeTenants.map((tenant) => _TenantCard(tenant: tenant)),
              ],
              if (inactiveTenants.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Penyewa Tidak Aktif (${inactiveTenants.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 12),
                ...inactiveTenants.map((tenant) => _TenantCard(
                      tenant: tenant,
                      isActive: false,
                    )),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddTenantPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TenantCard extends StatelessWidget {
  final Tenant tenant;
  final bool isActive;

  const _TenantCard({
    required this.tenant,
    this.isActive = true,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TenantDetailPage(tenant: tenant),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: isActive
                    ? AppTheme.primaryColor.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                child: Icon(
                  Icons.person,
                  size: 30,
                  color: isActive ? AppTheme.primaryColor : Colors.grey,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tenant.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isActive ? null : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tenant.phone,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    if (tenant.contractEndDate != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tenant.daysUntilContractEnd > 0
                                ? '${tenant.daysUntilContractEnd} hari lagi'
                                : 'Kontrak berakhir',
                            style: TextStyle(
                              fontSize: 12,
                              color: tenant.daysUntilContractEnd < 30
                                  ? Colors.orange
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.phone),
                color: AppTheme.primaryColor,
                onPressed: () => _makePhoneCall(tenant.phone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
