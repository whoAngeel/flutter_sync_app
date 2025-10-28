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
          ? const Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle, size: 64, color: Colors.green),
                  SizedBox(height: 16),
                  Text(
                    'No hay formularios pendientes',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pendingForms.length,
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
