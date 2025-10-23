import 'package:dio/dio.dart';
import 'package:offline_test/models/form_data_model.dart';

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
    // para logging
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('');
          print('📤 REQUEST ════════════════════════════════════════');
          print('Method: ${options.method}');
          print('URL: ${options.uri}');
          print('Headers: ${options.headers}');
          if (options.data != null) {
            print('Body: ${_truncatedData(options.data.toString())}');
          }
          print('════════════════════════════════════════════════════');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('');
          print('📥 RESPONSE ═══════════════════════════════════════');
          print('Status Code: ${response.statusCode}');
          print('Data: ${_truncatedData(response.data.toString())}');
          print('════════════════════════════════════════════════════');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('');
          print('❌ ERROR ══════════════════════════════════════════');
          print('Type: ${error.type}');
          print('Message: ${error.message}');
          if (error.response != null) {
            print('Status Code: ${error.response?.statusCode}');
            print('Data: ${error.response?.data}');
          }
          print('════════════════════════════════════════════════════');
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
      final response = await _dio.post('/forms', data: form.toBackendMap());

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse(
          success: true,
          message: 'Formulario enviado con exito',
          data: response.data,
        );
      } else {
        return ApiResponse(
          success: false,
          message: 'Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(success: false, message: _handleDioError(e), error: e);
    } catch (e) {
      return ApiResponse(success: false, message: 'Error desconocido');
    }
  }

  Future<ApiResponse> sendFormBatch(List<FormDataModel> forms) async {
    try {
      final response = await _dio.post(
        '/forms/batch',
        data: {'forms': forms.map((f) => f.toBackendMap()).toList()},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse(
          success: true,
          message: '${forms.length} Formularios enviados',
        );
      } else {
        return ApiResponse(
          success: false,
          message: 'Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(success: false, message: _handleDioError(e), error: e);
    } catch (e) {
      return ApiResponse(success: false, message: 'Error desconocido');
    }
  }

  Future<bool> checkConnection() async {
    try {
      final response = await _dio.get(
        '/health',
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error al verificar la conexion');
      return false;
    }
  }

  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Tiempo de conexión agotado';
      case DioExceptionType.sendTimeout:
        return 'Tiempo de envío agotado';
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de recepción agotado';
      case DioExceptionType.badResponse:
        return 'Respuesta incorrecta del servidor (${error.response?.statusCode})';
      case DioExceptionType.cancel:
        return 'Petición cancelada';
      case DioExceptionType.connectionError:
        return 'Error de conexión. Verifica tu internet';
      case DioExceptionType.badCertificate:
        return 'Certificado SSL inválido';
      case DioExceptionType.unknown:
        return 'Error desconocido: ${error.message}';
    }
  }

  void dispose() {
    _dio.close();
    print('API Service cerrado');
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
