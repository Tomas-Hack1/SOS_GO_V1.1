import '../constants/api_constants.dart';
import '../models/guia_ap.dart';
import '../services/api_service.dart';

class GuiaApService {
  static Future<List<GuiaAp>> getPorTipoEmergencia(int tipoId) async {
    final res  = await ApiService.get(ApiConstants.guiasAp(tipoId));
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => GuiaAp.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
