import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/theme/app_theme.dart';
import 'package:kostku/core/utils/currency_utils.dart';
import 'package:kostku/features/tenant/data/models/tenant.dart';
import 'package:kostku/features/tenant/providers/tenant_provider.dart';
import 'package:kostku/features/tenant/presentation/pages/edit_tenant_page.dart';
import 'package:kostku/features/tenant/presentation/widgets/check_out_dialog.dart';
import 'package:kostku/features/property/providers/property_provider.dart';
import 'package:kostku/shared/widgets/platform_image.dart';
import 'package:url_launcher/url_launcher.dart';

class TenantDetailPage extends ConsumerWidget {
  final Tenant tenant;

  const TenantDetailPage({super.key, required this.tenant});

  Future<void> _makePhoneCall(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Penyewa'),
        content: Text(
          'Apakah Anda yakin ingin menghapus data penyewa ${tenant.name}?\n\nTindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(tenantNotifierProvider.notifier).deleteTenant(tenant.id!);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _showCheckOutDialog(BuildContext context, WidgetRef ref) async {
    await showDialog(
      context: context,
      builder: (context) => CheckOutDialog(
        tenantName: tenant.name,
        onConfirm: (checkOutDate, latitude, longitude, address) async {
          final updatedTenant = tenant.copyWith(
            checkOutDate: checkOutDate,
            checkOutLatitude: latitude,
            checkOutLongitude: longitude,
            checkOutAddress: address,
          );
          
          await ref.read(tenantNotifierProvider.notifier).updateTenant(updatedTenant);
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${tenant.name} telah di-check-out'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomAsync = ref.watch(roomByIdProvider(tenant.roomId));

    return Scaffold(
      appBar: AppBar(
        title: Text(tenant.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EditTenantPage(tenant: tenant),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: ListView(
        children: [
          // Profile Photo Section
          if (tenant.profilePhoto != null && tenant.profilePhoto!.isNotEmpty)
            Hero(
              tag: 'tenant_${tenant.id}',
              child: PlatformImage(
                imagePath: tenant.profilePhoto!,
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildNoPhotoPlaceholder();
                },
              ),
            )
          else
            _buildNoPhotoPlaceholder(),

          // Info Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Status
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nama Penyewa',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tenant.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: tenant.isActive 
                            ? AppTheme.statusAvailable 
                            : Colors.grey,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tenant.isActive ? 'Aktif' : 'Tidak Aktif',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Contact Info
                const Text(
                  'Informasi Kontak',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _ContactCard(
                  icon: Icons.phone,
                  label: 'Telepon',
                  value: tenant.phone,
                  onTap: () => _makePhoneCall(tenant.phone),
                ),
                const SizedBox(height: 8),
                if (tenant.email != null && tenant.email!.isNotEmpty)
                  _ContactCard(
                    icon: Icons.email,
                    label: 'Email',
                    value: tenant.email!,
                    onTap: () => _sendEmail(tenant.email!),
                  ),
                const SizedBox(height: 24),

                // Room Info
                const Text(
                  'Informasi Kamar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                roomAsync.when(
                  data: (room) {
                    if (room == null) {
                      return const Text('Kamar tidak ditemukan');
                    }
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.meeting_room, size: 40),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Kamar ${room.number}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        room.type,
                                        style: TextStyle(color: Colors.grey[600]),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        CurrencyUtils.formatCurrency(room.price),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) => Text('Error: $error'),
                ),
                const SizedBox(height: 24),

                // Contract Info
                const Text(
                  'Informasi Kontrak',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: 'Tanggal Check-in',
                  value: _formatDate(tenant.checkInDate),
                  icon: Icons.login,
                ),
                const SizedBox(height: 8),
                if (tenant.contractEndDate != null)
                  _InfoRow(
                    label: 'Akhir Kontrak',
                    value: _formatDate(tenant.contractEndDate!),
                    icon: Icons.event,
                    valueColor: tenant.daysUntilContractEnd < 30 
                        ? Colors.red 
                        : null,
                  ),
                const SizedBox(height: 8),
                if (tenant.contractEndDate != null)
                  _InfoRow(
                    label: 'Sisa Waktu Kontrak',
                    value: '${tenant.daysUntilContractEnd} hari',
                    icon: Icons.timer,
                    valueColor: tenant.daysUntilContractEnd < 30 
                        ? Colors.red 
                        : AppTheme.statusAvailable,
                  ),
                const SizedBox(height: 24),

                // Emergency Contact
                if (tenant.emergencyContactName != null || 
                    tenant.emergencyContact != null) ...[
                  const Text(
                    'Kontak Darurat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (tenant.emergencyContactName != null)
                    _InfoRow(
                      label: 'Nama',
                      value: tenant.emergencyContactName!,
                      icon: Icons.person,
                    ),
                  const SizedBox(height: 8),
                  if (tenant.emergencyContact != null)
                    _ContactCard(
                      icon: Icons.phone,
                      label: 'Telepon Darurat',
                      value: tenant.emergencyContact!,
                      onTap: () => _makePhoneCall(tenant.emergencyContact!),
                    ),
                  const SizedBox(height: 24),
                ],

                // KTP Photo
                if (tenant.ktpPhoto != null && tenant.ktpPhoto!.isNotEmpty) ...[
                  const Text(
                    'Foto KTP',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: PlatformImage(
                      imagePath: tenant.ktpPhoto!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.image, size: 50),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Metadata
                const Divider(),
                const SizedBox(height: 16),
                _InfoRow(
                  label: 'Dibuat',
                  value: _formatDate(tenant.createdAt),
                  icon: Icons.access_time,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  label: 'Terakhir diupdate',
                  value: _formatDate(tenant.updatedAt),
                  icon: Icons.update,
                ),
                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    if (tenant.isActive) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showCheckOutDialog(context, ref),
                          icon: const Icon(Icons.logout),
                          label: const Text('Check-Out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => EditTenantPage(tenant: tenant),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Data'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _confirmDelete(context, ref),
                        icon: const Icon(Icons.delete),
                        label: const Text('Hapus'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoPhotoPlaceholder() {
    return Container(
      height: 250,
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada foto profil',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppTheme.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
