import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kostku/features/property/data/models/room.dart';
import 'package:kostku/features/property/data/repositories/property_repository.dart';

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository();
});

final roomsProvider = FutureProvider<List<Room>>((ref) async {
  final repository = ref.watch(propertyRepositoryProvider);
  return await repository.getAllRooms();
});

final roomsByStatusProvider = FutureProvider.family<List<Room>, String>((ref, status) async {
  final repository = ref.watch(propertyRepositoryProvider);
  return await repository.getRoomsByStatus(status);
});

final roomByIdProvider = FutureProvider.family<Room?, int>((ref, id) async {
  final repository = ref.watch(propertyRepositoryProvider);
  return await repository.getRoomById(id);
});

final roomStatisticsProvider = Provider<AsyncValue<Map<String, int>>>((ref) {
  final roomsAsync = ref.watch(roomNotifierProvider);
  
  return roomsAsync.when(
    data: (rooms) {
      final stats = {
        'total': rooms.length,
        'available': rooms.where((r) => r.status == 'available').length,
        'occupied': rooms.where((r) => r.status == 'occupied').length,
        'maintenance': rooms.where((r) => r.status == 'maintenance').length,
      };
      return AsyncValue.data(stats);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

class RoomNotifier extends StateNotifier<AsyncValue<List<Room>>> {
  final PropertyRepository repository;

  RoomNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadRooms();
  }

  Future<void> loadRooms() async {
    state = const AsyncValue.loading();
    try {
      final rooms = await repository.getAllRooms();
      state = AsyncValue.data(rooms);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addRoom(Room room) async {
    await repository.createRoom(room);
    await loadRooms();
  }

  Future<void> updateRoom(Room room) async {
    await repository.updateRoom(room);
    await loadRooms();
  }

  Future<void> deleteRoom(int id) async {
    await repository.deleteRoom(id);
    await loadRooms();
  }
}

final roomNotifierProvider = StateNotifierProvider<RoomNotifier, AsyncValue<List<Room>>>((ref) {
  final repository = ref.watch(propertyRepositoryProvider);
  return RoomNotifier(repository);
});
