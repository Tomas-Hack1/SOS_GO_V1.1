import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/usuario.dart';
import '../services/api_service.dart';
import '../storage/app_storage.dart';

class AuthService {
  // ── Usuario ───────────────────────────────────────────────────────────────

  static Future<Usuario> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.login, data: {
      'email_usuario'   : email,
      'password_usuario': password,
    });

    final token   = res.data['token']   as String;
    final usuario = Usuario.fromJson(res.data['usuario'] as Map<String, dynamic>);

    await AppStorage.saveToken(token);
    await AppStorage.saveUserId(usuario.id);
    await AppStorage.saveRol('usuario');

    return usuario;
  }

  static Future<Usuario> register({
    required String nombre,
    required String apellidos,
    required String username,
    required String email,
    required String password,
    required String tipoDoc,
    required String numDoc,
    required String telefono,
    required String tipoSangre,
  }) async {
    final res = await ApiService.post(ApiConstants.register, data: {
      'nombre_usuario'                : nombre,
      'apellidos_usuario'             : apellidos,
      'username_usuario'              : username,
      'email_usuario'                 : email,
      'password_usuario'              : password,
      'password_usuario_confirmation' : password,
      'tipo_doc_usuario'              : tipoDoc,
      'num_doc_usuario'               : numDoc,
      'telefono_usuario'              : telefono,
      'tipo_sangre_usuario'           : tipoSangre,
    });

    final token   = res.data['token']   as String;
    final usuario = Usuario.fromJson(res.data['usuario'] as Map<String, dynamic>);

    await AppStorage.saveToken(token);
    await AppStorage.saveUserId(usuario.id);
    await AppStorage.saveRol('usuario');

    return usuario;
  }

  // ── Paramédico ────────────────────────────────────────────────────────────

  static Future<Usuario> loginParamedico({
    required String username,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.paramedicoLogin, data: {
      'username_paramedico': username,
      'password_paramedico': password,
    });

    final token      = res.data['token']      as String;
    final paramedico = Usuario.fromParamedicoJson(
        res.data['paramedico'] as Map<String, dynamic>);

    await AppStorage.saveToken(token);
    await AppStorage.saveUserId(paramedico.id);
    await AppStorage.saveRol('paramedico');

    return paramedico;
  }

  // ── Sesión activa ─────────────────────────────────────────────────────────

  /// Llama al endpoint correcto según el rol guardado en storage
  static Future<Usuario> me() async {
    final rol = await AppStorage.getRol();

    if (rol == 'paramedico') {
      final res = await ApiService.get(ApiConstants.paramedicoMe);
      return Usuario.fromParamedicoJson(res.data as Map<String, dynamic>);
    }

    final res = await ApiService.get(ApiConstants.me);
    return Usuario.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> logout() async {
    final rol = await AppStorage.getRol();
    try {
      if (rol == 'paramedico') {
        await ApiService.post(ApiConstants.paramedicoLogout);
      } else {
        await ApiService.post(ApiConstants.logout);
      }
    } on DioException {
      // ignorar errores de red en logout
    } finally {
      await AppStorage.clear();
    }
  }
}
