import 'package:flutter/material.dart';
import 'package:offline_test/services/api_service.dart';
import 'package:offline_test/services/hive_storage_service.dart';
import 'package:offline_test/services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('Iniciando la app');

  final storage = HiveStorageService();
  await storage.init();

  final api = ApiService(baseUrl: 'http://localhost:3000/api');

  final syncService = SyncService(storage, api);

  syncService.enableAutoSync(
    onSyncComplete: (result) {
      print('Sincronizacion automatica completada: ${result.message}');
    },
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
