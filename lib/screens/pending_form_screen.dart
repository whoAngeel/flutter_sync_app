import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/storage_provider.dart';

class PendingFormsScreen extends ConsumerWidget {
  const PendingFormsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingForms = ref.watch(pendingFormsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Formularios Pendientes (${pendingForms.length})'),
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
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(pendingFormsProvider);
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: pendingForms.length,
                itemBuilder: (context, index) {
                  final form = pendingForms[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            form.synced ? Colors.green : Colors.orange,
                        child: Icon(
                          form.synced ? Icons.check : Icons.pending,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(form.title),
                      subtitle: Text(
                        '${form.description.length > 50 ? form.description.substring(0, 50) : form.description}...\n'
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
            ),
    );
  }
}
