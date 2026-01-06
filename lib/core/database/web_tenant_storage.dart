import 'package:kostku/features/tenant/data/models/tenant.dart';

/// In-memory storage for tenant data on web platform
class WebTenantStorage {
  static final WebTenantStorage instance = WebTenantStorage._();
  WebTenantStorage._();

  final List<Tenant> _tenants = [];
  int _tenantIdCounter = 1;

  // Tenant operations
  int createTenant(Tenant tenant) {
    final newTenant = tenant.copyWith(id: _tenantIdCounter++);
    _tenants.add(newTenant);
    return newTenant.id!;
  }

  List<Tenant> getAllTenants() {
    return List.from(_tenants);
  }

  List<Tenant> getActiveTenants() {
    return _tenants.where((t) => t.checkOutDate == null).toList();
  }

  Tenant? getTenantById(int id) {
    try {
      return _tenants.firstWhere((tenant) => tenant.id == id);
    } catch (e) {
      return null;
    }
  }

  Tenant? getTenantByRoomId(int roomId) {
    try {
      return _tenants.firstWhere(
        (tenant) => tenant.roomId == roomId && tenant.checkOutDate == null,
      );
    } catch (e) {
      return null;
    }
  }

  int updateTenant(Tenant tenant) {
    final index = _tenants.indexWhere((t) => t.id == tenant.id);
    if (index != -1) {
      _tenants[index] = tenant;
      return 1;
    }
    return 0;
  }

  int deleteTenant(int id) {
    final initialLength = _tenants.length;
    _tenants.removeWhere((tenant) => tenant.id == id);
    return initialLength - _tenants.length;
  }

  List<Tenant> getTenantsWithExpiringContracts(int days) {
    final targetDate = DateTime.now().add(Duration(days: days));
    return _tenants.where((tenant) {
      if (tenant.checkOutDate != null) return false;
      if (tenant.contractEndDate == null) return false;
      return tenant.contractEndDate!.isBefore(targetDate) &&
          tenant.contractEndDate!.isAfter(DateTime.now());
    }).toList();
  }

  Map<String, dynamic> getTenantWithRoom(int tenantId) {
    final tenant = getTenantById(tenantId);
    if (tenant == null) return {};
    
    // For web, we don't have room join - just return tenant data
    return {
      ...tenant.toMap(),
      'room_number': 'N/A',
      'room_type': 'N/A',
    };
  }

  // Clear all data (for testing)
  void clear() {
    _tenants.clear();
    _tenantIdCounter = 1;
  }
}
