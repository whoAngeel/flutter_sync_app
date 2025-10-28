import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_test/models/form_data_model.dart';
import 'package:offline_test/services/hive_storage_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'storage_provider.g.dart';

@Riverpod(keepAlive: true)
HiveStorageService storage(Ref ref) {
  throw UnimplementedError('Storage debe ser inicializado en main');
}

// Provider para contar formularios pendientes
@riverpod
int pendingFormsCount(Ref ref) {
  final storage = ref.watch(storageProvider);
  return storage.getUnsyncedCount();
}

// Provider para obtener formularios pendientes
@riverpod
List<FormDataModel> pendingForms(Ref ref) {
  final storage = ref.watch(storageProvider);
  return storage.getPendingForms();
}

// Provider para obtener formularios no sincronizados
@riverpod
List<FormDataModel> unsyncedForms(Ref ref) {
  final storage = ref.watch(storageProvider);
  return storage.getUnsyncedForms();
}
