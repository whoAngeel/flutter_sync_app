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
                mainAxisAlignment: MainAxisAlignment.center,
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
                  child: ListTile(
                    title: Text(form.title),
                    leading: CircleAvatar(
                      backgroundColor: form.synced
                          ? Colors.green
                          : Colors.orange,
                      child: Icon(
                        form.synced ? Icons.check : Icons.pending,
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      '${form.description.substring(0, form.description.length > 50 ? 50 : form.description.length)}...\n '
                      '${form.createdAt.toString().substring(0, 19)}',
                    ),
                    trailing: form.synced
                        ? const Chip(
                            label: Text('Sincronizado'),
                            backgroundColor: Colors.green,
                          )
                        : const Chip(
                            label: Text('Pendiente'),
                            backgroundColor: Colors.orange,
                          ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
