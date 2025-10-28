import 'package:dio/dio.dart';
import 'package:offline_test/models/form_data_model.dart';
import 'logger_service.dart';

class ApiService {
  late final Dio _dio;
  final String baseUrl;

  ApiService({this.baseUrl = 'http://localhost:3000/api'}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          LoggerService.debug(
              '📤 REQUEST ════════════════════════════════════════');
          LoggerService.debug('Method: ${options.method}');
          LoggerService.debug('URL: ${options.uri}');
          LoggerService.debug('Headers: ${options.headers}');
          if (options.data != null) {
            LoggerService.debug(
                'Body: ${_truncatedData(options.data.toString())}');
          }
          LoggerService.debug(
              '════════════════════════════════════════════════════');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          LoggerService.info(
              '📥 RESPONSE ═══════════════════════════════════════');
          LoggerService.info('Status Code: ${response.statusCode}');
          LoggerService.info(
              'Data: ${_truncatedData(response.data.toString())}');
          LoggerService.info(
              '════════════════════════════════════════════════════');
          return handler.next(response);
        },
        onError: (error, handler) {
          LoggerService.error(
              '❌ ERROR ══════════════════════════════════════════');
          LoggerService.error('Type: ${error.type}');
          LoggerService.error('Message: ${error.message}');
          if (error.response != null) {
            LoggerService.error('Status Code: ${error.response?.statusCode}');
            LoggerService.error('Data: ${error.response?.data}');
          }
          LoggerService.error(
              '════════════════════════════════════════════════════');
          return handler.next(error);
        },
      ),
    );
  }

  String _truncatedData(String data, [int maxLength = 200]) {
    if (data.length <= maxLength) return data;
    return '${data.substring(0, maxLength)}... (trucado)';
  }

  // enviar un formulario
  Future<ApiResponse> sendForm(FormDataModel form) async {
    try {
      LoggerService.info('Enviando formulario: ${form.title}');
      final response = await _dio.post('/forms', data: form.toBackendMap());

      if (response.statusCode == 200 || response.statusCode == 201) {
        LoggerService.info('✅ Formulario enviado exitosamente');
        return ApiResponse(
          success: true,
          message: 'Formulario enviado con exito',
          data: response.data,
        );
      } else {
        LoggerService.warning(
            '⚠️ Error en respuesta del servidor: ${response.statusCode}');
        return ApiResponse(
          success: false,
          message: 'Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      LoggerService.error('❌ Error DioException al enviar formulario',
          error: e);
      return ApiResponse(success: false, message: _handleDioError(e), error: e);
    } catch (e) {
      LoggerService.error('❌ Error desconocido al enviar formulario', error: e);
      return ApiResponse(success: false, message: 'Error desconocido');
    }
  }

  Future<ApiResponse> sendFormBatch(List<FormDataModel> forms) async {
    try {
      LoggerService.info('Enviando lote de ${forms.length} formularios');
      final response = await _dio.post(
        '/forms/batch',
        data: {'forms': forms.map((f) => f.toBackendMap()).toList()},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        LoggerService.info('✅ Lote de formularios enviado exitosamente');
        return ApiResponse(
          success: true,
          message: '${forms.length} Formularios enviados',
        );
      } else {
        LoggerService.warning(
            '⚠️ Error en respuesta del servidor: ${response.statusCode}');
        return ApiResponse(
          success: false,
          message: 'Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      LoggerService.error('❌ Error DioException al enviar lote', error: e);
      return ApiResponse(success: false, message: _handleDioError(e), error: e);
    } catch (e) {
      LoggerService.error('❌ Error desconocido al enviar lote', error: e);
      return ApiResponse(success: false, message: 'Error desconocido');
    }
  }

  Future<bool> checkConnection() async {
    try {
      LoggerService.debug('🔍 Verificando conexión al servidor...');
      final response = await _dio.get(
        '/health',
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );

      final isConnected = response.statusCode == 200;
      if (isConnected) {
        LoggerService.info('✅ Conexión al servidor exitosa');
      } else {
        LoggerService.warning(
            '⚠️ Servidor respondió con código: ${response.statusCode}');
      }
      return isConnected;
    } catch (e) {
      LoggerService.error('❌ Error al verificar la conexión', error: e);
      return false;
    }
  }

  String _handleDioError(DioException error) {
    String message;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Tiempo de conexión agotado';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Tiempo de envío agotado';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Tiempo de recepción agotado';
        break;
      case DioExceptionType.badResponse:
        message =
            'Respuesta incorrecta del servidor (${error.response?.statusCode})';
        break;
      case DioExceptionType.cancel:
        message = 'Petición cancelada';
        break;
      case DioExceptionType.connectionError:
        message = 'Error de conexión. Verifica tu internet';
        break;
      case DioExceptionType.badCertificate:
        message = 'Certificado SSL inválido';
        break;
      case DioExceptionType.unknown:
        message = 'Error desconocido: ${error.message}';
        break;
    }
    LoggerService.error('❌ Error de red: $message', error: error);
    return message;
  }

  void dispose() {
    _dio.close();
    LoggerService.info('🔌 API Service cerrado');
  }
}

class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;
  final DioException? error;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
  });

  @override
  String toString() {
    return 'APIResponse(success: $success, message: $message)';
  }
}
