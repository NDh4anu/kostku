import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/theme/app_theme.dart';
import 'package:kostku/core/utils/image_utils.dart';
import 'package:kostku/features/payment/data/models/payment.dart';
import 'package:kostku/features/payment/providers/payment_provider.dart';
import 'package:kostku/features/tenant/providers/tenant_provider.dart';
import 'package:kostku/features/property/providers/property_provider.dart';
import 'package:kostku/shared/widgets/platform_image.dart';

class EditPaymentPage extends ConsumerStatefulWidget {
  final Payment payment;

  const EditPaymentPage({super.key, required this.payment});

  @override
  ConsumerState<EditPaymentPage> createState() => _EditPaymentPageState();
}

class _EditPaymentPageState extends ConsumerState<EditPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  
  int? _selectedTenantId;
  DateTime? _paymentDate;
  String _status = 'paid';
  String? _receiptPhotoPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    _selectedTenantId = widget.payment.tenantId;
    _amountController.text = widget.payment.amount.toString();
    _paymentDate = widget.payment.paidDate;
    _status = widget.payment.status;
    _receiptPhotoPath = widget.payment.receiptPhoto;
    _notesController.text = widget.payment.notes ?? '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickReceiptPhoto() async {
    final path = await ImageUtils.pickImage();
    if (path != null) {
      setState(() {
        _receiptPhotoPath = path;
      });
    }
  }

  Future<void> _selectPaymentDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (picked != null) {
      setState(() {
        _paymentDate = picked;
      });
    }
  }

  Future<void> _updatePayment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedTenantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih penyewa terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_paymentDate == null && _status == 'paid') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tanggal pembayaran'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final amount = double.parse(_amountController.text.trim());
      
      final updatedPayment = widget.payment.copyWith(
        tenantId: _selectedTenantId!,
        amount: amount,
        paidDate: _paymentDate,
        status: _status,
        receiptPhoto: _receiptPhotoPath,
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await ref.read(paymentNotifierProvider.notifier).updatePayment(updatedPayment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pembayaran berhasil diupdate'),
            backgroundColor: AppTheme.statusAvailable,
          ),
        );
        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onTenantSelected(int? tenantId) async {
    setState(() {
      _selectedTenantId = tenantId;
    });

    if (tenantId != null && tenantId != widget.payment.tenantId) {
      // Auto-fill amount from room price only if tenant changed
      try {
        final tenantsAsync = ref.read(tenantNotifierProvider);
        final roomsAsync = ref.read(roomNotifierProvider);
        
        tenantsAsync.whenData((tenants) {
          final tenant = tenants.firstWhere((t) => t.id == tenantId);
          
          roomsAsync.whenData((rooms) {
            final room = rooms.firstWhere((r) => r.id == tenant.roomId);
            if (mounted) {
              setState(() {
                _amountController.text = room.price.toString();
              });
            }
          });
        });
      } catch (e) {
        debugPrint('Error auto-filling amount: $e');
      }
    }
  }

  String get _currentMonth {
    return widget.payment.month;
  }

  @override
  Widget build(BuildContext context) {
    final tenantsAsync = ref.watch(activeTenantsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Pembayaran'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info Card
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Bulan: $_currentMonth',
                        style: TextStyle(
                          color: Colors.blue.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tenant Selection
            const Text(
              'Pilih Penyewa',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            tenantsAsync.when(
              data: (tenants) {
                if (tenants.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.info_outline, size: 48, color: Colors.orange),
                          const SizedBox(height: 8),
                          const Text(
                            'Tidak ada penyewa aktif',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tambahkan penyewa terlebih dahulu',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return DropdownButtonFormField<int>(
                  value: _selectedTenantId,
                  decoration: const InputDecoration(
                    labelText: 'Penyewa',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  items: tenants.map((tenant) {
                    return DropdownMenuItem(
                      value: tenant.id,
                      child: Text(tenant.name),
                    );
                  }).toList(),
                  onChanged: _onTenantSelected,
                  validator: (value) {
                    if (value == null) {
                      return 'Pilih penyewa';
                    }
                    return null;
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('Error: $error'),
            ),
            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Jumlah Pembayaran',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
                hintText: '0',
                prefixText: 'Rp ',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jumlah harus diisi';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Jumlah tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Payment Status
            const Text(
              'Status Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.info),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'paid', child: Text('Lunas')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'overdue', child: Text('Terlambat')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _status = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Payment Date
            if (_status == 'paid') ...[
              const Text(
                'Tanggal Pembayaran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _selectPaymentDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 12),
                      Text(
                        _paymentDate == null
                            ? 'Pilih tanggal pembayaran'
                            : '${_paymentDate!.day}/${_paymentDate!.month}/${_paymentDate!.year}',
                        style: TextStyle(
                          fontSize: 16,
                          color: _paymentDate == null ? Colors.grey : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Receipt Photo
            const Text(
              'Bukti Pembayaran (Opsional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildPhotoSection(),
            const SizedBox(height: 24),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Catatan (Opsional)',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
                hintText: 'Tambahkan catatan jika diperlukan',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Update Button
            ElevatedButton(
              onPressed: _isLoading ? null : _updatePayment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Update Pembayaran',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    if (_receiptPhotoPath != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PlatformImage(
              imagePath: _receiptPhotoPath!,
              height: 200,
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
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  onPressed: _pickReceiptPhoto,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => setState(() => _receiptPhotoPath = null),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: _pickReceiptPhoto,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[100],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey[600]),
              const SizedBox(height: 8),
              Text(
                'Tap untuk upload bukti pembayaran',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
