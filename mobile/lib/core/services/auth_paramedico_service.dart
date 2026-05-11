import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/paramedico.dart';
import '../services/api_service.dart';
import '../storage/app_storage.dart';

class AuthParamedicoService {
  static Future<Paramedico> login({
    required String username,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.paramedicoLogin, data: {
      'username_paramedico': username,
      'password_paramedico': password,
    });

    final token      = res.data['token'] as String;
    final paramedico = Paramedico.fromJson(res.data['paramedico'] as Map<String, dynamic>);

    await AppStorage.saveToken(token);
    await AppStorage.saveUserId(paramedico.id);
    await AppStorage.saveUserType('paramedico');

    return paramedico;
  }

  static Future<Paramedico> me() async {
    final res = await ApiService.get(ApiConstants.paramedicoMe);
    return Paramedico.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> logout() async {
    try {
      await ApiService.post(ApiConstants.paramedicoLogout);
    } on DioException {
      // ignorar errores de red en logout
    } finally {
      await AppStorage.clear();
    }
  }
}
