import 'package:flutter/material.dart';
import 'package:offline_test/screens/form_screen.dart';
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
  runApp(MyApp(storage: storage, syncService: syncService));
}

class MyApp extends StatelessWidget {
  final HiveStorageService storage;
  final SyncService syncService;

  const MyApp({required this.storage, required this.syncService, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Sync App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: FormScreen(storage: storage, syncService: syncService),
    );
  }
}
