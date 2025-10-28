import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker_web/image_picker_web.dart';
import '../providers/form_provider.dart' as form_provider;
import '../providers/sync_provider.dart';
import '../providers/storage_provider.dart';
import 'pending_form_screen.dart';

class FormScreenRiverpod extends ConsumerStatefulWidget {
  const FormScreenRiverpod({super.key});

  @override
  ConsumerState<FormScreenRiverpod> createState() => _FormScreenRiverpodState();
}

class _FormScreenRiverpodState extends ConsumerState<FormScreenRiverpod> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future(() {
      _checkConnectivity();
      _listenToConnectivity();
    });
  }

  Future<void> _checkConnectivity() async {
    await ref.read(connectivityStatusProvider.notifier).refresh();
  }

  void _listenToConnectivity() {
    final syncService = ref.read(syncProvider);

    syncService.onConnectivityChanged.listen((isOnline) {
      ref.read(connectivityStatusProvider.notifier).refresh();

      if (isOnline) {
        _showSnackBar('🌐 Conexión restaurada', Colors.green);
        _autoSync();
      } else {
        _showSnackBar('📵 Sin conexión', Colors.orange);
      }
    });
  }

  Future<void> _autoSync() async {
    final pendingCount = ref.read(pendingFormsCountProvider);
    if (pendingCount > 0) {
      await ref.read(formSynchronizerProvider.notifier).syncNow();
    }
  }

  Future<void> _pickImage() async {
    final pickedImage = await ImagePickerWeb.getImageAsBytes();
    if (pickedImage != null) {
      ref
          .read(form_provider.formControllerProvider.notifier)
          .updateImage(pickedImage);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Actualizar el estado del formulario con los valores de los controllers
    ref
        .read(form_provider.formControllerProvider.notifier)
        .updateTitle(_titleController.text);
    ref
        .read(form_provider.formControllerProvider.notifier)
        .updateDescription(_descriptionController.text);

    final result = await ref
        .read(form_provider.formControllerProvider.notifier)
        .submitForm();

    _showSnackBar(
      result.message,
      result.success
          ? (result.isWarning ? Colors.orange : Colors.green)
          : Colors.red,
    );

    if (result.success) {
      _titleController.clear();
      _descriptionController.clear();
    }
  }

  Future<void> _manualSync() async {
    final pendingCount = ref.read(pendingFormsCountProvider);

    if (pendingCount == 0) {
      _showSnackBar('No hay formularios pendientes', Colors.blue);
      return;
    }

    await ref.read(formSynchronizerProvider.notifier).syncNow();

    final syncState = ref.read(formSynchronizerProvider);

    syncState.when(
      data: (result) {
        if (result != null) {
          _showSnackBar(
            result.message,
            result.success ? Colors.green : Colors.orange,
          );
        }
      },
      loading: () {},
      error: (error, stack) {
        _showSnackBar('Error: $error', Colors.red);
      },
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPendingForms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PendingFormsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(form_provider.formControllerProvider);
    final connectivityState = ref.watch(connectivityStatusProvider);
    final pendingCount = ref.watch(pendingFormsCountProvider);
    final syncProgress = ref.watch(syncProgressProvider);

    final isOnline = connectivityState.value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulario Offline - Riverpod'),
        actions: [
          // Indicador de conexión
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Icon(
                isOnline ? Icons.cloud_done : Icons.cloud_off,
                color: isOnline ? Colors.green : Colors.red,
              ),
            ),
          ),
          // Contador de pendientes
          if (pendingCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: GestureDetector(
                  onTap: _showPendingForms,
                  child: Chip(
                    label: Text(
                      '$pendingCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: Colors.orange,
                    avatar: const Icon(
                      Icons.pending,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          // Botón de sincronizar
          if (syncProgress != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    value: syncProgress,
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.sync),
              onPressed: pendingCount > 0 ? _manualSync : null,
              tooltip: 'Sincronizar ahora',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Estado de conexión
              Card(
                color: isOnline ? Colors.green.shade50 : Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        isOnline ? Icons.wifi : Icons.wifi_off,
                        color: isOnline ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isOnline ? 'Conectado' : 'Sin conexión (modo offline)',
                        style: TextStyle(
                          color: isOnline
                              ? Colors.green.shade900
                              : Colors.orange.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Campo título
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El título es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Campo descripción
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La descripción es requerida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Botón para seleccionar imagen
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: Text(
                  formState.imageBytes == null
                      ? 'Seleccionar Imagen'
                      : 'Cambiar Imagen',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),

              // Preview de imagen
              if (formState.imageBytes != null) ...[
                const SizedBox(height: 16),
                Stack(
                  children: [
                    Container(
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          formState.imageBytes!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          ref
                              .read(
                                  form_provider.formControllerProvider.notifier)
                              .clearImage();
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),

              // Botón enviar
              ElevatedButton.icon(
                onPressed: formState.isSubmitting ? null : _submitForm,
                icon: formState.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  formState.isSubmitting ? 'Enviando...' : 'Enviar Formulario',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
