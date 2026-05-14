import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../storage/app_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status  = AuthStatus.unknown;
  Usuario?   _usuario;
  String?    _error;
  bool       _loading = false;

  AuthStatus get status  => _status;
  Usuario?   get usuario => _usuario;
  String?    get error   => _error;
  bool       get loading => _loading;

  // Verificar sesion guardada al iniciar la app
  Future<void> verificarSesion() async {
    final loggedIn = await AppStorage.isLoggedIn();
    if (!loggedIn) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _usuario = await AuthService.me();
      _status  = AuthStatus.authenticated;
    } catch (_) {
      await AppStorage.clear();
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> loginParamedico(String username, String password) async {
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      _usuario = await AuthService.loginParamedico(
          username: username, password: password);
      _status  = AuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error   = ApiService.mensajeError(e);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error   = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _usuario = await AuthService.login(email: email, password: password);
      _status  = AuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error   = ApiService.mensajeError(e);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error   = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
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
    _loading = true;
    _error   = null;
    notifyListeners();

    try {
      _usuario = await AuthService.register(
        nombre    : nombre,
        apellidos : apellidos,
        username  : username,
        email     : email,
        password  : password,
        tipoDoc   : tipoDoc,
        numDoc    : numDoc,
        telefono  : telefono,
        tipoSangre: tipoSangre,
      );
      _status  = AuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error   = ApiService.mensajeError(e);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error   = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _usuario = null;
    _status  = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Actualiza sólo la fotoUrl del usuario en memoria después de subirla.
  void actualizarFoto(String fotoUrl) {
    if (_usuario == null) return;
    _usuario = Usuario(
      id             : _usuario!.id,
      nombre         : _usuario!.nombre,
      apellidos      : _usuario!.apellidos,
      nombreCompleto : _usuario!.nombreCompleto,
      username       : _usuario!.username,
      email          : _usuario!.email,
      tipoDoc        : _usuario!.tipoDoc,
      numDoc         : _usuario!.numDoc,
      telefono       : _usuario!.telefono,
      tipoSangre     : _usuario!.tipoSangre,
      fotoUrl        : fotoUrl,
      rol            : _usuario!.rol,
    );
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
