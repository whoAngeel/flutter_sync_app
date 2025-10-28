import 'package:logger/logger.dart';

class LoggerService {
  static final Logger _logger = Logger(
      printer: PrettyPrinter(
          methodCount: 1, // muestra 1 metodo en el stack trace
          errorMethodCount: 5, // muestra 5 metodos para errores
          lineLength: 100,
          colors: true, // logs coloridos
          printEmojis: true, //
          dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart));

  static void debug(String message) {
    _logger.d(message);
  }

  static void info(String message) {
    _logger.i(message);
  }

  static void warning(String message) {
    _logger.w(message);
  }

  static void error(String message, {dynamic error, StackTrace? stackTrace}) {
    _logger.e(message,
        error: error, stackTrace: stackTrace ?? StackTrace.current);
  }
}
