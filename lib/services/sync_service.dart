import 'dart:async';
import 'dart:nativewrappers/_internal/vm/bin/vmservice_io.dart';
import 'dart:nativewrappers/_internal/vm/lib/ffi_allocation_patch.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:offline_test/models/form_data_model.dart';
import 'package:offline_test/services/api_service.dart';
import 'package:offline_test/services/hive_storage_service.dart';

class SyncService {
  final HiveStorageService _storage;
  final ApiService _api;
  final Connectivity _connectivity = Connectivity();

  bool _isSyncing = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _autoSyncTimer;

  SyncService(this._storage, this._api);

  // verificar si hay conexion a internet
  Future<bool> hasInternetConnection() async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  // Verificar si el servidor esta disponible
  Future<bool> canReachServer() async {
    final hasInternet = await hasInternetConnection();

    if (!hasInternet) return false;
    return await _api.checkConnection();
  }

  // sincronizar todos los formularios pendientes
  Future<SyncResult> syncPendingForms({
    Function(int current, int total)? onProgress,
  }) async {
    if (_isSyncing) {
      return SyncResult(
        success: false,
        synced: 0,
        failed: 0,
        message: 'Sincronizacion en progreso',
      );
    }

    _isSyncing = true;
    int syncedCount = 0;
    int failedCount = 0;
    List<String> errors = [];
    try {
      final canSync = await canReachServer();
      if (!canSync) {
        return SyncResult(
          success: false,
          synced: 0,
          failed: 0,
          message: 'Sin conexion al servidor',
        );
      }

      final pendingForms = _storage.getUnsyncedForms();

      if (pendingForms.isEmpty) {
        return SyncResult(
          success: true,
          synced: 0,
          failed: 0,
          message: 'No hay formularios pendientes',
        );
      }
      print(
        'Iniciando sincronizacion de ${pendingForms.length} formularios...',
      );

      for (int i = 0; i < pendingForms.length; i++) {
        final form = pendingForms[i];

        onProgress?.call(i + 1, pendingForms.length);

        print(
          'Enviando formulario ${i + 1}/${pendingForms.length}: ${form.title}',
        );

        final response = await _api.sendForm(form);
        if (response.success) {
          await _storage.markAsSynced(form.id);
          syncedCount++;
          print('Formulario ${form.id} sincronizado');
        } else {
          failedCount++;
          errors.add(response.message);
          print('Error en formulario ${form.id}: ${response.message}');
        }

        if (i < pendingForms.length - 1) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      // limpiar formularios sincronizados despues de un tiempo
      if (syncedCount > 0) {
        await Future.delayed(const Duration(seconds: 2));
        await _storage.deleteSyncedForms();
      }

      final success = failedCount == 0;
      final message = success
          ? 'Sincronizacion completada ($syncedCount/$syncedCount)'
          : 'Sincronizados $syncedCount, fallidos: $failedCount';

      return SyncResult(
        success: success,
        synced: syncedCount,
        failed: failedCount,
        message: message,
        errors: errors,
      );
    } catch (e) {
      print('Error durante la sincronizacion: $e');
      return SyncResult(
        success: false,
        synced: syncedCount,
        failed: failedCount,
        message: 'Error durante la sincronizacion: $e',
      );
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> trySendImmediately(FormDataModel form) async {
    final canSync = await canReachServer();
    if (!canSync) return false;
    final response = await _api.sendForm(form);
    return response.success;
  }

  void enableAutoSync({Function(SyncResult)? onSyncComplete}) {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) async {
      final hasConnection = results.contains(ConnectivityResult.none);

      if (hasConnection) {
        print('Conexion detecatada, intentando sincronizar...');
        // esperar un poco para que la conexion se establezca
        await Future.delayed(const Duration(seconds: 2));
        final result = await syncPendingForms();
        onSyncComplete?.call(result);
      } else {
        print('Sin conexion a internet');
      }
    });
    print('Sincronizacion automatica habilitada');
  }

  void enablePeriodicSync({
    Duration interval = const Duration(minutes: 5),
    Function(SyncResult)? onSyncComplete,
  }) {
    _autoSyncTimer?.cancel();

    _autoSyncTimer = Timer.periodic(interval, (timer) async {
      print('Sincronizacion periodica iniciada');
      final result = await syncPendingForms();
      onSyncComplete?.call(result);
    });
    print(
      'Sincronizacion periodica habilitada (cada ${interval.inMinutes}) minutos',
    );
  }

  // obtener stream de cambios de conectividad
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((results) {
      return !results.contains(ConnectivityResult.none);
    });
  }

  // detener los servicios automaticos
  void dispose() {
    _connectivitySubscription?.cancel();
    _autoSyncTimer?.cancel();
    print('Servicios de sincronizacion detenidos');
  }
}

class SyncResult {
  final bool success;
  final int synced;
  final int failed;
  final String message;
  final List<String> errors;

  SyncResult({
    required this.success,
    required this.synced,
    required this.failed,
    required this.message,
    this.errors = const [],
  });

  @override
  String toString() {
    return 'SyncResult(success: $success, synced: $synced, failed: $failed)';
  }
}
