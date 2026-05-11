import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../services/api_service.dart';

class PasswordResetService {
  /// Solicita el envío del código OTP al correo
  static Future<String> solicitar(String email) async {
    try {
      final res = await ApiService.post(ApiConstants.passwordSolicitar, data: {
        'email_usuario': email,
      });
      return res.data['message'] as String? ?? 'Código enviado';
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  /// Verifica si el código OTP es válido (sin cambiar contraseña)
  static Future<bool> verificar(String email, String codigo) async {
    try {
      final res = await ApiService.post(ApiConstants.passwordVerificar, data: {
        'email_usuario': email,
        'codigo'       : codigo,
      });
      return res.data['valido'] as bool? ?? false;
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  /// Cambia la contraseña usando el código OTP validado
  static Future<String> resetear({
    required String email,
    required String codigo,
    required String nuevaPassword,
  }) async {
    try {
      final res = await ApiService.post(ApiConstants.passwordResetear, data: {
        'email_usuario'                   : email,
        'codigo'                          : codigo,
        'password_usuario'                : nuevaPassword,
        'password_usuario_confirmation'   : nuevaPassword,
      });
      return res.data['message'] as String? ?? 'Contraseña actualizada';
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }
}
