import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../storage/app_storage.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Accept'       : 'application/json',
      'Content-Type' : 'application/json',
      // ── Desactiva caché en todos los requests ──────────────────────────
      // Laravel: php artisan config:clear && php artisan cache:clear
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma'       : 'no-cache',
      'Expires'      : '0',
    },
  ))
    ..interceptors.add(PrettyDioLogger(
      requestHeader: false,
      requestBody : true,
      responseBody: true,
      compact     : true,
    ))
    ..interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Token de autenticación
        final token = await AppStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        // Añade timestamp para evitar caché a nivel de URL
        options.queryParameters['_t'] = DateTime.now().millisecondsSinceEpoch;
        handler.next(options);
      },
      onError: (error, handler) {
        handler.next(error);
      },
    ));

  static Future<Response> get(String url, {Map<String, dynamic>? params}) =>
      _dio.get(url, queryParameters: params);

  static Future<Response> post(String url, {dynamic data}) =>
      _dio.post(url, data: data);

  static Future<Response> postForm(String url, FormData form) =>
      _dio.post(url, data: form,
          options: Options(contentType: 'multipart/form-data'));

  static Future<Response> patch(String url, {dynamic data}) =>
      _dio.patch(url, data: data);

  static Future<Response> delete(String url) => _dio.delete(url);

  // ── Extrae el mensaje de error de la respuesta del backend Laravel ────────
  static String mensajeError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      if (data.containsKey('message')) return data['message'] as String;
      if (data.containsKey('errors')) {
        final errors = data['errors'] as Map;
        return errors.values.first[0] as String;
      }
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de espera agotado. Verifica tu conexión.';
      case DioExceptionType.connectionError:
        return 'No se puede conectar al servidor. ¿Está corriendo el backend?';
      default:
        return 'Error inesperado. Intenta de nuevo.';
    }
  }
}
