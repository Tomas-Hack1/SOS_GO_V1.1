import 'package:flutter/material.dart';
import '../models/paramedico.dart';
import '../services/auth_paramedico_service.dart';
import '../storage/app_storage.dart';

enum ParamedicoAuthStatus { unknown, authenticated, unauthenticated }

class AuthParamedicoProvider extends ChangeNotifier {
  ParamedicoAuthStatus _status    = ParamedicoAuthStatus.unknown;
  Paramedico?          _paramedico;
  String?              _error;
  bool                 _loading   = false;

  ParamedicoAuthStatus get status     => _status;
  Paramedico?          get paramedico => _paramedico;
  String?              get error      => _error;
  bool                 get loading    => _loading;

  Future<void> verificarSesion() async {
    final loggedIn = await AppStorage.isLoggedIn();
    final userType = await AppStorage.getUserType();

    if (!loggedIn || userType != 'paramedico') {
      _status = ParamedicoAuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _paramedico = await AuthParamedicoService.me();
      _status     = ParamedicoAuthStatus.authenticated;
    } catch (_) {
      await AppStorage.clear();
      _status = ParamedicoAuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _paramedico = await AuthParamedicoService.login(
        username: username,
        password: password,
      );
      _status  = ParamedicoAuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error   = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthParamedicoService.logout();
    _paramedico = null;
    _status     = ParamedicoAuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
