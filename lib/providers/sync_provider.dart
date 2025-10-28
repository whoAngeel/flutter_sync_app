import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_test/services/hive_storage_service.dart';
import 'package:offline_test/services/logger_service.dart';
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
      LoggerService.info('🔄 Auto-sync: ${result.message}');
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
class FormSynchronizer extends AsyncNotifier<SyncResult?> {
  @override
  FutureOr<SyncResult?> build() {
    return null;
  }

  Future<void> syncNow() async {
    // verificar si el provider sigue activo
    if (!ref.mounted) {
      LoggerService.warning('Sync Cancelado, provider desmontado');
      return;
    }
    state = const AsyncValue.loading();

    try {
      if (!ref.mounted) return;
      final storageService = ref.read(storageProvider);
      final apiService = ref.read(apiProvider);

      // verificar antes de cada operacion asincrona
      if (!ref.mounted) return;

      final pendingForms = await storageService.getPendingForms();

      if (!ref.mounted) return;
      if (pendingForms.isEmpty) {
        state = AsyncValue.data(SyncResult(
            success: true,
            message: 'No hay formularios pendientes',
            synced: 0,
            failed: 0));
        return;
      }
      if (!ref.mounted) return;
      final result = await apiService.sendFormBatch(pendingForms);
      if (!ref.mounted) return;
      if (result.success) {
        for (final form in pendingForms) {
          if (!ref.mounted) return;
          await storageService.deleteForm(form.id);
        }
        if (!ref.mounted) return;

        state = AsyncValue.data(SyncResult(
            success: true,
            message: '${pendingForms.length} formularios sincronizados',
            synced: pendingForms.length,
            failed: 0));
        return;
      }
    } catch (e, stackTrace) {
      if (!ref.mounted) return;
      state = AsyncValue.error(e, stackTrace);
    }
  }
}
