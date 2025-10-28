import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_test/providers/storage_provider.dart';
import 'package:offline_test/providers/sync_provider.dart';
import 'package:offline_test/screens/form_screen.dart';
import 'package:offline_test/services/hive_storage_service.dart';
import 'package:offline_test/services/logger_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LoggerService.init();

  FlutterError.onError = (details) {
    LoggerService.fatal('Error de flutter no capturado',
        error: details.exception, stackTrace: details.stack);
  };

  final storage = HiveStorageService();
  await storage.init();
  runApp(ProviderScope(
      // Override del storage provider con la instancia inicializada
      overrides: [storageProvider.overrideWithValue(storage)],
      child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncProvider);
    return MaterialApp(
      title: 'Offline Sync App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const FormScreenRiverpod(),
    );
  }
}
