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

class AddRoomPage extends ConsumerStatefulWidget {
  const AddRoomPage({super.key});

  @override
  ConsumerState<AddRoomPage> createState() => _AddRoomPageState();
}

class _AddRoomPageState extends ConsumerState<AddRoomPage> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _priceController = TextEditingController();
  
  String _selectedType = 'Standard';
  String _selectedStatus = AppConstants.roomStatusAvailable;
  
  // Facilities
  final Map<String, bool> _facilities = {
    'AC': false,
    'WiFi': false,
    'Water Heater': false,
    'Kamar Mandi Dalam': false,
    'Kasur': false,
    'Lemari': false,
    'Meja & Kursi': false,
    'Jendela': false,
  };
  
  String? _photoPath;
  bool _isLoading = false;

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

  Future<void> _saveRoom() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final room = Room(
        number: _numberController.text.trim(),
        type: _selectedType,
        price: double.parse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')),
        status: _selectedStatus,
        facilities: _getSelectedFacilities().join(', '), // Convert list to comma-separated string
        photoUrl: _photoPath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(roomNotifierProvider.notifier).addRoom(room);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kamar berhasil ditambahkan'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Kamar'),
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
            const Text(
              'Foto Kamar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (_photoPath != null)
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
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          _photoPath = null;
                        });
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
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

            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveRoom,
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
                      'Simpan Kamar',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
