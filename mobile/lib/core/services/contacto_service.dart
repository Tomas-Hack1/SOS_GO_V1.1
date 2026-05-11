import '../constants/api_constants.dart';
import '../models/contacto_emergencia.dart';
import '../services/api_service.dart';

class ContactoService {
  static Future<List<ContactoEmergencia>> getPorUsuario(int usuarioId) async {
    final res  = await ApiService.get(ApiConstants.contactosPorUsuario(usuarioId));
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => ContactoEmergencia.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<ContactoEmergencia> crear({
    required int    usuarioId,
    required String nombre,
    required String telefono,
    required String relacion,
    bool esPrincipal = false,
  }) async {
    final res = await ApiService.post(ApiConstants.contactosEmergencia, data: {
      'usuario_id'       : usuarioId,
      'nombre_contacto'  : nombre,
      'telefono_contacto': telefono,
      'relacion_contacto': relacion,
      'es_principal'     : esPrincipal,
    });
    final data = res.data['data'] ?? res.data;
    return ContactoEmergencia.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> eliminar(int id) async {
    await ApiService.delete('${ApiConstants.contactosEmergencia}/$id');
  }
}
