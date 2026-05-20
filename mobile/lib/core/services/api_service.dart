import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../storage/app_storage.dart';
import 'package:flutter/material.dart';
import '../constants/globals.dart';
import '../../features/auth/role_selection_screen.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
  ))
    ..interceptors.add(PrettyDioLogger(
      requestHeader: false,
      requestBody: true,
      responseBody: true,
      compact: true,
    ))
    ..interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Agrega el token automaticamente a cada request
        final token = await AppStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401) {
          await AppStorage.clear();
          if (navigatorKey.currentContext != null) {
            Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
              (route) => false,
            );
          }
        }
        handler.next(error);
      },
    ));

  static Future<Response> get(String url, {Map<String, dynamic>? params}) =>
      _dio.get(url, queryParameters: params);

  static Future<Response> post(String url, {dynamic data}) =>
      _dio.post(url, data: data);

  static Future<Response> patch(String url, {dynamic data}) =>
      _dio.patch(url, data: data);

  static Future<Response> delete(String url) => _dio.delete(url);

  // Extrae el mensaje de error de la respuesta del backend Laravel
  static String mensajeError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      if (data.containsKey('message')) return data['message'] as String;
      if (data.containsKey('errors')) {
        final errors = data['errors'] as Map;
        return errors.values.first[0] as String;
      }
    }
    if (e.type == DioExceptionType.connectionTimeout) {
      return 'No se puede conectar al servidor. Verifica tu conexion.';
    }
    return 'Error inesperado. Intenta de nuevo.';
  }
}
