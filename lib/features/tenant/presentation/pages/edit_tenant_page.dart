import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/theme/app_theme.dart';
import 'package:kostku/core/utils/image_utils.dart';
import 'package:kostku/features/tenant/data/models/tenant.dart';
import 'package:kostku/features/tenant/providers/tenant_provider.dart';
import 'package:kostku/features/property/providers/property_provider.dart';
import 'package:kostku/shared/widgets/platform_image.dart';

class EditTenantPage extends ConsumerStatefulWidget {
  final Tenant tenant;

  const EditTenantPage({super.key, required this.tenant});

  @override
  ConsumerState<EditTenantPage> createState() => _EditTenantPageState();
}

class _EditTenantPageState extends ConsumerState<EditTenantPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _emergencyContactController;
  late final TextEditingController _emergencyPhoneController;
  
  late int? _selectedRoomId;
  late DateTime? _checkInDate;
  late DateTime? _contractEndDate;
  
  String? _ktpPhotoPath;
  String? _profilePhotoPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Pre-fill with existing data
    _nameController = TextEditingController(text: widget.tenant.name);
    _phoneController = TextEditingController(text: widget.tenant.phone);
    _emailController = TextEditingController(text: widget.tenant.email ?? '');
    _emergencyContactController = TextEditingController(
      text: widget.tenant.emergencyContactName ?? '',
    );
    _emergencyPhoneController = TextEditingController(
      text: widget.tenant.emergencyContact ?? '',
    );
    
    _selectedRoomId = widget.tenant.roomId;
    _checkInDate = widget.tenant.checkInDate;
    _contractEndDate = widget.tenant.contractEndDate;
    _ktpPhotoPath = widget.tenant.ktpPhoto;
    _profilePhotoPath = widget.tenant.profilePhoto;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickKtpPhoto() async {
    final path = await ImageUtils.pickImage();
    if (path != null) {
      setState(() {
        _ktpPhotoPath = path;
      });
    }
  }

  Future<void> _pickProfilePhoto() async {
    final path = await ImageUtils.pickImage();
    if (path != null) {
      setState(() {
        _profilePhotoPath = path;
      });
    }
  }

  Future<void> _selectCheckInDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _checkInDate = picked;
      });
    }
  }

  Future<void> _selectContractEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _contractEndDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _contractEndDate = picked;
      });
    }
  }

  Future<void> _updateTenant() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRoomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kamar terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_checkInDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tanggal check-in'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_contractEndDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tanggal akhir kontrak'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedTenant = widget.tenant.copyWith(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        roomId: _selectedRoomId!,
        ktpPhoto: _ktpPhotoPath,
        profilePhoto: _profilePhotoPath,
        checkInDate: _checkInDate!,
        contractEndDate: _contractEndDate!,
        emergencyContactName: _emergencyContactController.text.trim().isEmpty 
            ? null 
            : _emergencyContactController.text.trim(),
        emergencyContact: _emergencyPhoneController.text.trim().isEmpty 
            ? null 
            : _emergencyPhoneController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await ref.read(tenantNotifierProvider.notifier).updateTenant(updatedTenant);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data penyewa berhasil diupdate'),
            backgroundColor: AppTheme.statusAvailable,
          ),
        );
        Navigator.of(context).pop();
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

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Penyewa'),
        content: Text(
          'Apakah Anda yakin ingin menghapus data penyewa ${widget.tenant.name}?\n\nTindakan ini tidak dapat dibatalkan.',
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

    if (confirmed == true && mounted) {
      try {
        await ref.read(tenantNotifierProvider.notifier).deleteTenant(widget.tenant.id!);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Penyewa berhasil dihapus'),
              backgroundColor: AppTheme.statusAvailable,
            ),
          );
          Navigator.of(context).pop();
          Navigator.of(context).pop();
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
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(roomNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit ${widget.tenant.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama harus diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Nomor Telepon',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
                hintText: '08123456789',
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nomor telepon harus diisi';
                }
                if (value.length < 10) {
                  return 'Nomor telepon minimal 10 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email (Opsional)',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
                hintText: 'email@example.com',
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (!value.contains('@')) {
                    return 'Email tidak valid';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Room Selection
            const Text(
              'Kamar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            roomsAsync.when(
              data: (rooms) {
                final availableRooms = rooms.where((r) => 
                  r.status == 'available' || r.id == widget.tenant.roomId
                ).toList();
                
                return DropdownButtonFormField<int>(
                  value: _selectedRoomId,
                  decoration: const InputDecoration(
                    labelText: 'Kamar',
                    prefixIcon: Icon(Icons.meeting_room),
                    border: OutlineInputBorder(),
                  ),
                  items: availableRooms.map((room) {
                    return DropdownMenuItem(
                      value: room.id,
                      child: Text('Kamar ${room.number} - ${room.type}'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRoomId = value;
                    });
                  },
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (error, stack) => Text('Error: $error'),
            ),
            const SizedBox(height: 24),

            // Check-in Date
            const Text(
              'Tanggal Check-in',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectCheckInDate,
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
                      _checkInDate == null
                          ? 'Pilih tanggal check-in'
                          : '${_checkInDate!.day}/${_checkInDate!.month}/${_checkInDate!.year}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Contract End Date
            const Text(
              'Tanggal Akhir Kontrak',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectContractEndDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event),
                    const SizedBox(width: 12),
                    Text(
                      _contractEndDate == null
                          ? 'Pilih tanggal akhir kontrak'
                          : '${_contractEndDate!.day}/${_contractEndDate!.month}/${_contractEndDate!.year}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Emergency Contact
            const Text(
              'Kontak Darurat (Opsional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emergencyContactController,
              decoration: const InputDecoration(
                labelText: 'Nama Kontak Darurat',
                prefixIcon: Icon(Icons.contact_emergency),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emergencyPhoneController,
              decoration: const InputDecoration(
                labelText: 'Nomor Kontak Darurat',
                prefixIcon: Icon(Icons.phone_in_talk),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 24),

            // KTP Photo
            const Text(
              'Foto KTP',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildPhotoSection(
              photoPath: _ktpPhotoPath,
              onTap: _pickKtpPhoto,
              onRemove: () => setState(() => _ktpPhotoPath = null),
              label: 'KTP',
            ),
            const SizedBox(height: 24),

            // Profile Photo
            const Text(
              'Foto Profil (Opsional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildPhotoSection(
              photoPath: _profilePhotoPath,
              onTap: _pickProfilePhoto,
              onRemove: () => setState(() => _profilePhotoPath = null),
              label: 'Profil',
            ),
            const SizedBox(height: 32),

            // Update Button
            ElevatedButton(
              onPressed: _isLoading ? null : _updateTenant,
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
                      'Update Penyewa',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 12),

            // Delete Button
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _confirmDelete,
              icon: const Icon(Icons.delete),
              label: const Text('Hapus Penyewa'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection({
    required String? photoPath,
    required VoidCallback onTap,
    required VoidCallback onRemove,
    required String label,
  }) {
    if (photoPath != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PlatformImage(
              imagePath: photoPath,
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
                  onPressed: onTap,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: onRemove,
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
      onTap: onTap,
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
                'Tap untuk upload foto $label',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
