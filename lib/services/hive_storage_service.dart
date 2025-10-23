import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:offline_test/models/form_data_model.dart';

class HiveStorageService {
  static const String PENDING_FORMS_BOX = 'pending_forms_box';

  Box<Map>? _pendingFormsBox;

  // inicializar hive
  Future<void> init() async {
    await Hive.initFlutter();
    _pendingFormsBox = await Hive.openBox<Map>(PENDING_FORMS_BOX);
    print('Hive Inicializdo correctamente');
    print(
      'Formulario pendiente en almacenamiento: ${_pendingFormsBox!.length}',
    );
  }

  Future<void> savePendingForm(FormDataModel form) async {
    await _pendingFormsBox!.put(form.id, form.toMap());
    print('Formulario guardado localmente: ${form.id}');
  }

  // obtener todos los formularios pendientes
  List<FormDataModel> getPendingForms() {
    final forms = _pendingFormsBox!.values
        .map((map) => FormDataModel.fromMap(Map<String, dynamic>.from(map)))
        .toList();
    // ordenar por fecha de creacion
    forms.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return forms;
  }

  // obtener solo formularios no sincronizados
  List<FormDataModel> getUnsyncedForms() {
    return getPendingForms().where((form) => !form.synced).toList();
  }

  // obtener un formulario por id
  FormDataModel? getFormById(String id) {
    final map = _pendingFormsBox!.get(id);
    if (map == null) return null;
    return FormDataModel.fromMap(Map<String, dynamic>.from(map));
  }

  // actualizar un formulario
  Future<void> updateForm(FormDataModel form) async {
    await _pendingFormsBox!.put(form.id, form.toMap());
    print('Formulario actualizado: ${form.id}');
  }

  // Marcar formulario como sincronizado
  Future<void> markAsSynced(String id) async {
    final form = getFormById(id);
    if (form != null) {
      final updatedForm = form.copyWith(synced: true);
      await updateForm(updatedForm);
      print('Formulario marcado como sincronizado: ${form.id}');
    }
  }

  // Eliminar un formulario
  Future<void> deleteForm(String id) async {
    await _pendingFormsBox!.delete(id);
    print('Formulario eliminado: $id');
  }

  // eliminar todos los formularios sincronizados
  Future<int> deleteSyncedForms() async {
    final syncedForms = getPendingForms().where((form) => form.synced).toList();
    for (var form in syncedForms) {
      await deleteForm(form.id);
    }

    print('${syncedForms.length} formularios sincronizados eliminados');
    return syncedForms.length;
  }

  // contar fomularios pendientes
  int getPendingCount() {
    return _pendingFormsBox!.length;
  }

  // contar formularios no sincronizados
  int getUnsyncedCount() {
    return getUnsyncedForms().length;
  }

  // limpiar todo (util para pruebas)
  Future<void> clearAll() async {
    await _pendingFormsBox!.clear();
    print('Todos los datos eliminados');
  }

  Stream<BoxEvent> watchChanges() {
    return _pendingFormsBox!.watch();
  }

  // cerra la base de datos
  Future<void> close() async {
    await _pendingFormsBox!.clear();
    print('HIVE cerrado');
  }
}
