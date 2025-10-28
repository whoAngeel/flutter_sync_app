// lib/providers/form_provider.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../models/form_data_model.dart';
import 'storage_provider.dart';
import 'sync_provider.dart';

part 'form_provider.g.dart';

// Estado del formulario
class FormState {
  final String title;
  final String description;
  final Uint8List? imageBytes;
  final bool isSubmitting;

  FormState({
    this.title = '',
    this.description = '',
    this.imageBytes,
    this.isSubmitting = false,
  });

  FormState copyWith({
    String? title,
    String? description,
    Uint8List? imageBytes,
    bool? isSubmitting,
    bool clearImage = false,
  }) {
    return FormState(
      title: title ?? this.title,
      description: description ?? this.description,
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

@riverpod
class FormController extends _$FormController {
  @override
  FormState build() {
    return FormState();
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateDescription(String description) {
    state = state.copyWith(description: description);
  }

  void updateImage(Uint8List? imageBytes) {
    state = state.copyWith(imageBytes: imageBytes);
  }

  void clearImage() {
    state = state.copyWith(clearImage: true);
  }

  void clearForm() {
    state = FormState();
  }

  Future<FormSubmitResult> submitForm() async {
    if (state.title.trim().isEmpty || state.description.trim().isEmpty) {
      return FormSubmitResult(
        success: false,
        message: 'Título y descripción son requeridos',
      );
    }

    state = state.copyWith(isSubmitting: true);

    try {
      final storage = ref.read(storageProvider);
      final syncService = ref.read(syncProvider);
      final isOnline = await syncService.hasInternetConnection();

      final form = FormDataModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: state.title.trim(),
        description: state.description.trim(),
        imageBase64:
            state.imageBytes != null ? base64Encode(state.imageBytes!) : null,
        createdAt: DateTime.now(),
        synced: false,
      );

      if (isOnline) {
        // Intentar enviar directamente
        final success = await syncService.trySendImmediately(form);

        if (success) {
          clearForm();

          // Invalidar providers
          ref.invalidate(pendingFormsCountProvider);
          ref.invalidate(pendingFormsProvider);

          return FormSubmitResult(
            success: true,
            message: '✅ Formulario enviado exitosamente',
          );
        } else {
          // Falló, guardar localmente
          await storage.savePendingForm(form);
          clearForm();

          // Invalidar providers
          ref.invalidate(pendingFormsCountProvider);
          ref.invalidate(pendingFormsProvider);

          return FormSubmitResult(
            success: true,
            message: '⚠️ Error al enviar. Guardado para sincronizar después',
            isWarning: true,
          );
        }
      } else {
        // Sin conexión, guardar localmente
        await storage.savePendingForm(form);
        clearForm();

        // Invalidar providers
        ref.invalidate(pendingFormsCountProvider);
        ref.invalidate(pendingFormsProvider);

        return FormSubmitResult(
          success: true,
          message: '💾 Sin conexión. Formulario guardado localmente',
          isWarning: true,
        );
      }
    } catch (e) {
      return FormSubmitResult(
        success: false,
        message: '❌ Error: $e',
      );
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }
}

// Resultado del envío del formulario
class FormSubmitResult {
  final bool success;
  final String message;
  final bool isWarning;

  FormSubmitResult({
    required this.success,
    required this.message,
    this.isWarning = false,
  });
}
