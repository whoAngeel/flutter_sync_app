import 'package:flutter/foundation.dart';

import 'package:logger/logger.dart';
import 'remote_log_output.dart'; // Crearemos este archivo a continuación

class LoggerService {
  // Hacemos el logger 'late final' para inicializarlo en init()
  late final Logger _logger;

  // Usamos un patrón Singleton para tener una única instancia
  static final LoggerService _instance = LoggerService._internal();
  factory LoggerService() => _instance;
  LoggerService._internal();

  /// Inicializa el servicio de logging.
  /// Debe llamarse en main.dart antes de runApp()
  static Future<void> init() async {
    _instance._logger = await _createLogger();
  }

  /// Crea la configuración del Logger basada en el entorno
  static Future<Logger> _createLogger() async {
    final List<LogOutput> outputs = [];
    late LogPrinter printer;

    if (kReleaseMode) {
      // --- Configuración de PRODUCCIÓN ---

      // 1. Salida a la consola (solo warnings y errores)
      outputs.add(ConsoleOutput());

      // 2. Salida a servicio remoto (Sentry, Firebase, etc.)
      outputs.add(RemoteLogOutput());

      // Usamos un printer simple para producción
      printer = SimplePrinter(
        printTime: true,
        colors: false,
      );

      return Logger(
        level: Level.warning, // Solo loguear warning, error y fatal
        printer: printer,
        output: MultiOutput(outputs),
      );
    } else {
      // --- Configuración de DESARROLLO ---

      // 1. Salida a la consola
      outputs.add(ConsoleOutput());

      // Usamos el printer bonito que tenías
      printer = PrettyPrinter(
        methodCount: 1,
        errorMethodCount: 5,
        lineLength: 100,
        colors: true,
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      );

      return Logger(
        level: Level.trace, // Loguear todo (trace, debug, info, etc.)
        printer: printer,
        output: MultiOutput(outputs),
      );
    }
  }

  // --- Métodos de Logging Públicos ---

  /// Nivel 'Trace' (el más bajo, para seguimiento muy detallado)
  static void trace(String message) {
    _instance._logger.t(message);
  }

  /// Nivel 'Debug' (para variables, estados temporales)
  static void debug(String message) {
    _instance._logger.d(message);
  }

  /// Nivel 'Info' (para eventos de flujo de app, ej: "Usuario inició sesión")
  static void info(String message) {
    _instance._logger.i(message);
  }

  /// Nivel 'Warning' (para situaciones inesperadas pero no críticas)
  static void warning(String message) {
    _instance._logger.w(message);
  }

  /// Nivel 'Error' (para errores capturados, ej: fallos de API, excepciones)
  static void error(String message, {dynamic error, StackTrace? stackTrace}) {
    _instance._logger.e(
      message,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Nivel 'Fatal' (para errores que crashean la app)
  static void fatal(String message, {dynamic error, StackTrace? stackTrace}) {
    _instance._logger.f(
      message,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
