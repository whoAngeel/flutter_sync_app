import 'dart:convert';
import 'dart:nativewrappers/_internal/vm/bin/vmservice_io.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker_web/image_picker_web.dart';
import 'package:offline_test/models/form_data_model.dart';
import 'package:offline_test/screens/pending_form_screen.dart';
import 'package:offline_test/services/hive_storage_service.dart';
import 'package:offline_test/services/sync_service.dart';

class FormScreen extends StatefulWidget {
  final HiveStorageService storage;
  final SyncService syncService;

  const FormScreen({required this.storage, required this.syncService, Key? key})
    : super(key: key);

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  Uint8List? _imageBytes;
  bool _isSubmitting = false;
  bool _isOnline = false;
  int _pendingCount = 0;
  double? _syncProgress;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _checkConnectivity() async {
    widget.syncService.onConnectivityChanged.listen((isOnline) {
      setState(() {
        _isOnline = isOnline;
      });
      if (isOnline) {
        _showSnackBar('Conexion restaurada', Colors.green);
        _autoSync();
      } else {
        _showSnackBar('Sin conexion a internet', Colors.red);
      }
    });
  }

  void _listToStorageChanges() {
    widget.storage.watchChanges().listen((event) {
      _updatePendingCount();
    });
  }

  Future<void> _updatePendingCount() async {
    final count = widget.storage.getUnsyncedCount();
    if (mounted) {
      setState(() {
        _pendingCount = count;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedImage = await ImagePickerWeb.getImageAsBytes();
    if (pickedImage != null) {
      setState(() {
        _imageBytes = pickedImage;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final form = FormDataModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        imageBase64: _imageBytes != null ? base64Encode(_imageBytes!) : null,
        createdAt: DateTime.now(),
        synced: false,
      );

      // intentar envair directamente si hay conexion
      if (_isOnline) {
        final success = await widget.syncService.trySendImmediately(form);
        if (success) {
          _showSnackBar('Formulario enviado con exito', Colors.green);
          _clearForm();
        } else {
          // fallo, guardar localmente
          await widget.storage.savePendingForm(form);
          _showSnackBar('Formulario para sincronizar despues', Colors.orange);
          _clearForm();
        }
      } else {
        // sin conexion guardar localmente
        await widget.storage.savePendingForm(form);
        _showSnackBar(
          'Sin conexion: Formulario guardado localmente',
          Colors.blue,
        );
        _clearForm();
      }
    } catch (e) {
      _showSnackBar('Error al enviar el formulario', Colors.red);
    } finally {
      setState(() {
        _isSubmitting = false;
      });
      await _updatePendingCount();
    }
  }

  Future<void> _autoSync() async {
    if (_pendingCount == 0) return;
    setState(() {
      _syncProgress = 0;
    });

    final result = await widget.syncService.syncPendingForms(
      onProgress: (current, total) {
        setState(() {
          _syncProgress = current / total;
        });
      },
    );

    setState(() {
      _syncProgress = null;
    });

    if (result.synced > 0) {
      _showSnackBar(result.message, Colors.green);
    } else if (result.failed > 0) {
      _showSnackBar(result.message, Colors.orange);
    }

    await _updatePendingCount();
  }

  Future<void> _manualSync() async {
    if (_pendingCount == 0) {
      _showSnackBar('No hay formularios pendientes', Colors.blue);
      return;
    }

    setState(() {
      _syncProgress = 0;
    });

    final result = await widget.syncService.syncPendingForms(
      onProgress: (current, total) {
        setState(() {
          _syncProgress = current / total;
        });
      },
    );

    setState(() {
      _syncProgress = null;
    });

    _showSnackBar(
      result.message,
      result.success ? Colors.green : Colors.orange,
    );
    await _updatePendingCount();
  }

  void _clearForm() {
    _titleController.clear();
    _descriptionController.clear();
    setState(() {
      _imageBytes = null;
    });
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPendingForms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PendingFormScreen(
          storage: widget.storage,
          syncService: widget.syncService,
        ),
      ),
    ).then((_) => _updatePendingCount());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulario offline'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Icon(_isOnline ? Icons.cloud_done : Icons.cloud_off),
            ),
          ),
          if (_pendingCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: GestureDetector(
                  onTap: _showPendingForms,
                  child: Chip(
                    label: Text(
                      '$_pendingCount',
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

          if (_syncProgress != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    value: _syncProgress,
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              onPressed: _pendingCount > 0 ? _manualSync : null,
              icon: const Icon(Icons.sync),
              tooltip: 'Sincronizar ahora',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                color: _isOnline ? Colors.green.shade50 : Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [Icon(_isOnline ? Icons.wifi : Icons.wifi_off)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
