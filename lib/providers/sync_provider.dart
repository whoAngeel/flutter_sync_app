// lib/providers/sync_provider.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/sync_service.dart';
import 'storage_provider.dart';
import 'api_provider.dart';

part 'sync_provider.g.dart';

@Riverpod(keepAlive: true)
SyncService sync(Ref ref) {
  final storage = ref.watch(storageProvider);
  final api = ref.watch(apiProvider);

  final syncService = SyncService(storage, api);

  // Habilitar sincronización automática
  syncService.enableAutoSync(
    onSyncComplete: (result) {
      print('🔄 Auto-sync: ${result.message}');
      // Invalidar providers para actualizar UI
      ref.invalidate(pendingFormsCountProvider);
      ref.invalidate(pendingFormsProvider);
      ref.invalidate(unsyncedFormsProvider);
    },
  );

  // Cleanup al destruir
  ref.onDispose(() {
    syncService.dispose();
  });

  return syncService;
}

// Provider para estado de conexión
@riverpod
class ConnectivityStatus extends _$ConnectivityStatus {
  @override
  Future<bool> build() async {
    final syncService = ref.watch(syncProvider);
    return await syncService.hasInternetConnection();
  }

  // Actualizar estado de conexión
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final syncService = ref.read(syncProvider);
      return await syncService.hasInternetConnection();
    });
  }
}

// Provider para progreso de sincronización
@riverpod
class SyncProgress extends _$SyncProgress {
  @override
  double? build() {
    return null;
  }

  void update(double? progress) {
    state = progress;
  }
}

// Provider para sincronizar formularios
@riverpod
class FormSynchronizer extends _$FormSynchronizer {
  @override
  FutureOr<SyncResult?> build() {
    return null;
  }

  Future<void> syncNow() async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final syncService = ref.read(syncProvider);
      final progressNotifier = ref.read(syncProgressProvider.notifier);

      final result = await syncService.syncPendingForms(
        onProgress: (current, total) {
          progressNotifier.update(current / total);
        },
      );

      progressNotifier.update(null);

      // Invalidar providers
      ref.invalidate(pendingFormsCountProvider);
      ref.invalidate(pendingFormsProvider);
      ref.invalidate(unsyncedFormsProvider);

      return result;
    });
  }
}
