import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/features/tenant/data/models/tenant.dart';
import 'package:kostku/features/tenant/data/repositories/tenant_repository.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return TenantRepository();
});

final tenantsProvider = FutureProvider<List<Tenant>>((ref) async {
  final repository = ref.watch(tenantRepositoryProvider);
  return await repository.getAllTenants();
});

final activeTenantsProvider = FutureProvider<List<Tenant>>((ref) async {
  final repository = ref.watch(tenantRepositoryProvider);
  return await repository.getActiveTenants();
});

final tenantByIdProvider = FutureProvider.family<Tenant?, int>((ref, id) async {
  final repository = ref.watch(tenantRepositoryProvider);
  return await repository.getTenantById(id);
});

final tenantByRoomIdProvider = FutureProvider.family<Tenant?, int>((ref, roomId) async {
  final repository = ref.watch(tenantRepositoryProvider);
  return await repository.getTenantByRoomId(roomId);
});

final expiringContractsProvider = FutureProvider.family<List<Tenant>, int>((ref, days) async {
  final repository = ref.watch(tenantRepositoryProvider);
  return await repository.getTenantsWithExpiringContracts(days);
});

class TenantNotifier extends StateNotifier<AsyncValue<List<Tenant>>> {
  final TenantRepository repository;

  TenantNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadTenants();
  }

  Future<void> loadTenants() async {
    state = const AsyncValue.loading();
    try {
      final tenants = await repository.getAllTenants();
      state = AsyncValue.data(tenants);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addTenant(Tenant tenant) async {
    await repository.createTenant(tenant);
    await loadTenants();
  }

  Future<void> updateTenant(Tenant tenant) async {
    await repository.updateTenant(tenant);
    await loadTenants();
  }

  Future<void> deleteTenant(int id) async {
    await repository.deleteTenant(id);
    await loadTenants();
  }
}

final tenantNotifierProvider = StateNotifierProvider<TenantNotifier, AsyncValue<List<Tenant>>>((ref) {
  final repository = ref.watch(tenantRepositoryProvider);
  return TenantNotifier(repository);
});
