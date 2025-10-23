import 'dart:nativewrappers/_internal/vm/lib/ffi_patch.dart';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:offline_test/services/hive_storage_service.dart';
import 'package:offline_test/services/sync_service.dart';

class PendingFormScreen extends StatelessWidget {
  final HiveStorageService storage;
  final SyncService syncService;

  const PendingFormScreen({
    required this.storage,
    required this.syncService,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pendingForms = storage.getPendingForms();

    return Scaffold(
      appBar: AppBar(
        title: Text('Formularios pendientes (${pendingForms.length})'),
      ),
      body: pendingForms.isEmpty
          ? const Center(child: Column(children: [

        ],
      ))
          : ListView.builder(
              itemBuilder: (context, index) {
                final form = pendingForms[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(title: Text(form.title)),
                );
              },
            ),
    );
  }
}
