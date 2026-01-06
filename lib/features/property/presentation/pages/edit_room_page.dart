import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/core/theme/app_theme.dart';
import 'package:kostku/core/constants/app_constants.dart';
import 'package:kostku/core/utils/image_utils.dart';
import 'package:kostku/features/property/data/models/room.dart';
import 'package:kostku/features/property/providers/property_provider.dart';
import 'package:kostku/shared/widgets/platform_image.dart';

class EditRoomPage extends ConsumerStatefulWidget {
  final Room room;

  const EditRoomPage({super.key, required this.room});

  @override
  ConsumerState<EditRoomPage> createState() => _EditRoomPageState();
}

class _EditRoomPageState extends ConsumerState<EditRoomPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _numberController;
  late final TextEditingController _priceController;
  
  late String _selectedType;
  late String _selectedStatus;
  
  late final Map<String, bool> _facilities;
  
  String? _photoPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with existing data
    _numberController = TextEditingController(text: widget.room.number);
    _priceController = TextEditingController(
      text: widget.room.price.toStringAsFixed(0),
    );
    
    _selectedType = widget.room.type;
    _selectedStatus = widget.room.status;
    _photoPath = widget.room.photoUrl;
    
    // Initialize facilities from existing data
    final existingFacilities = widget.room.facilitiesList;
    _facilities = {
      'AC': existingFacilities.contains('AC'),
      'WiFi': existingFacilities.contains('WiFi'),
      'Water Heater': existingFacilities.contains('Water Heater'),
      'Kamar Mandi Dalam': existingFacilities.contains('Kamar Mandi Dalam'),
      'Kasur': existingFacilities.contains('Kasur'),
      'Lemari': existingFacilities.contains('Lemari'),
      'Meja & Kursi': existingFacilities.contains('Meja & Kursi'),
      'Jendela': existingFacilities.contains('Jendela'),
    };
  }

  @override
  void dispose() {
    _numberController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final path = await ImageUtils.pickImage();
    if (path != null) {
      setState(() {
        _photoPath = path;
      });
    }
  }

  List<String> _getSelectedFacilities() {
    return _facilities.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
  }

  Future<void> _updateRoom() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedRoom = widget.room.copyWith(
        number: _numberController.text.trim(),
        type: _selectedType,
        price: double.parse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')),
        status: _selectedStatus,
        facilities: _getSelectedFacilities().join(', '),
        photoUrl: _photoPath,
        updatedAt: DateTime.now(),
      );

      await ref.read(roomNotifierProvider.notifier).updateRoom(updatedRoom);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kamar berhasil diupdate'),
            backgroundColor: AppTheme.statusAvailable,
          ),
        );
        Navigator.of(context).pop(); // Back to detail or list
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
        title: const Text('Hapus Kamar'),
        content: Text(
          'Apakah Anda yakin ingin menghapus kamar ${widget.room.number}?\n\nTindakan ini tidak dapat dibatalkan.',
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
        await ref.read(roomNotifierProvider.notifier).deleteRoom(widget.room.id!);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kamar berhasil dihapus'),
              backgroundColor: AppTheme.statusAvailable,
            ),
          );
          // Pop twice to go back to list (skip detail page)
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Kamar ${widget.room.number}'),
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
            // Room Number
            TextFormField(
              controller: _numberController,
              decoration: const InputDecoration(
                labelText: 'Nomor Kamar',
                hintText: 'Contoh: 101, A1, etc',
                prefixIcon: Icon(Icons.pin),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nomor kamar harus diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Room Type
            DropdownButtonFormField<String>(
              initialValue: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Tipe Kamar',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Standard', child: Text('Standard')),
                DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                DropdownMenuItem(value: 'Suite', child: Text('Suite')),
                DropdownMenuItem(value: 'Deluxe', child: Text('Deluxe')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Price
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Harga per Bulan',
                hintText: 'Contoh: 1500000',
                prefixIcon: Icon(Icons.attach_money),
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harga harus diisi';
                }
                final price = double.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
                if (price == null || price <= 0) {
                  return 'Harga harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Status
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status Kamar',
                prefixIcon: Icon(Icons.info),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: AppConstants.roomStatusAvailable,
                  child: Text('Tersedia'),
                ),
                DropdownMenuItem(
                  value: AppConstants.roomStatusOccupied,
                  child: Text('Terisi'),
                ),
                DropdownMenuItem(
                  value: AppConstants.roomStatusMaintenance,
                  child: Text('Maintenance'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
            const SizedBox(height: 24),

            // Facilities Section
            const Text(
              'Fasilitas',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: _facilities.keys.map((facility) {
                    return CheckboxListTile(
                      title: Text(facility),
                      value: _facilities[facility],
                      onChanged: (value) {
                        setState(() {
                          _facilities[facility] = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Photo Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Foto Kamar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_photoPath != null && _photoPath!.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _photoPath = null;
                      });
                    },
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('Hapus Foto'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_photoPath != null && _photoPath!.isNotEmpty)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: PlatformImage(
                      imagePath: _photoPath!,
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
                    bottom: 8,
                    right: 8,
                    child: FloatingActionButton.small(
                      onPressed: _pickImage,
                      child: const Icon(Icons.edit),
                    ),
                  ),
                ],
              )
            else
              InkWell(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[100],
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          'Tap untuk tambah foto',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 32),

            // Update Button
            ElevatedButton(
              onPressed: _isLoading ? null : _updateRoom,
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
                      'Update Kamar',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 12),

            // Delete Button
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _confirmDelete,
              icon: const Icon(Icons.delete),
              label: const Text('Hapus Kamar'),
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
}
