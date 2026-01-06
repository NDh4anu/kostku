import 'package:flutter/material.dart';
import 'package:kostku/core/services/location_service.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckOutDialog extends StatefulWidget {
  final String tenantName;
  final Function(DateTime checkOutDate, double? latitude, double? longitude, String? address) onConfirm;

  const CheckOutDialog({
    super.key,
    required this.tenantName,
    required this.onConfirm,
  });

  @override
  State<CheckOutDialog> createState() => _CheckOutDialogState();
}

class _CheckOutDialogState extends State<CheckOutDialog> {
  final LocationService _locationService = LocationService();
  bool _isLoadingLocation = false;
  Map<String, dynamic>? _locationData;
  String? _locationError;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      final locationData = await _locationService.getCurrentLocation();
      setState(() {
        _locationData = locationData;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        _locationError = e.toString().replaceAll('Exception: ', '');
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _openInMaps() async {
    if (_locationData != null) {
      final url = _locationService.getGoogleMapsUrl(
        _locationData!['latitude'],
        _locationData!['longitude'],
      );
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Check-Out Tenant'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to check out ${widget.tenantName}?',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              
              // Date Selection
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Check-Out Date',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // GPS Location Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 20,
                          color: _locationError != null ? Colors.red : Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'GPS Location',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        if (_isLoadingLocation)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else if (_locationError != null)
                          IconButton(
                            icon: const Icon(Icons.refresh, size: 20),
                            onPressed: _getCurrentLocation,
                            tooltip: 'Retry',
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isLoadingLocation)
                      const Text(
                        'Getting current location...',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      )
                    else if (_locationError != null)
                      Text(
                        _locationError!,
                        style: const TextStyle(fontSize: 12, color: Colors.red),
                      )
                    else if (_locationData != null) ...[
                      Text(
                        _locationData!['address'],
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Lat: ${_locationData!['latitude'].toStringAsFixed(6)}, '
                              'Lng: ${_locationData!['longitude'].toStringAsFixed(6)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _openInMaps,
                            icon: const Icon(Icons.map, size: 14),
                            label: const Text('View', style: TextStyle(fontSize: 11)),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              minimumSize: const Size(0, 0),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Note: GPS location will be saved as proof of check-out.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _locationData != null
              ? () {
                  widget.onConfirm(
                    _selectedDate,
                    _locationData!['latitude'],
                    _locationData!['longitude'],
                    _locationData!['address'],
                  );
                  Navigator.pop(context);
                }
              : null,
          child: const Text('Confirm Check-Out'),
        ),
      ],
    );
  }
}
