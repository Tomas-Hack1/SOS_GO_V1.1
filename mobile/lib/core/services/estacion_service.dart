import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/estacion.dart';
import '../services/api_service.dart';

class EstacionService {
  static Future<List<Estacion>> getAll() async {
    try {
      final res  = await ApiService.get(ApiConstants.estaciones);
      final data = res.data['data'] ?? res.data;
      return (data as List)
          .map((e) => Estacion.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }
}
