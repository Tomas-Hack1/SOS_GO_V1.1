import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/tipo_ambulancia.dart';
import '../services/api_service.dart';

class TipoAmbulanciaService {
  static Future<List<TipoAmbulancia>> getAll() async {
    try {
      final res  = await ApiService.get(ApiConstants.tiposAmbulancia);
      final data = res.data['data'] ?? res.data;
      return (data as List)
          .map((e) => TipoAmbulancia.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }
}
