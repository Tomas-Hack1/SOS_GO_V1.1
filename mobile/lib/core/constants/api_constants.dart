class ApiConstants {
  // 10.0.2.2 = localhost desde el emulador Android
  // Cambiar a tu IP real cuando pruebes en dispositivo fisico
  static const baseUrl = 'http://10.0.2.2:8000/api';

  // Auth
  static const login    = '$baseUrl/auth/login';
  static const register = '$baseUrl/auth/register';
  static const logout   = '$baseUrl/auth/logout';
  static const me       = '$baseUrl/auth/me';

  // Password reset
  static const passwordSolicitar = '$baseUrl/password/solicitar';
  static const passwordVerificar = '$baseUrl/password/verificar';
  static const passwordResetear  = '$baseUrl/password/resetear';

  // Solicitudes
  static const solicitudes = '$baseUrl/solicitudes';

  // Catalogos
  static const tiposEmergencia = '$baseUrl/tipos-emergencia';
  static const ambulanciasDisponibles = '$baseUrl/ambulancias/disponibles';

  // Device tokens
  static const deviceTokens = '$baseUrl/device-tokens';

  // GPS ambulancia
  static String ubicacionAmbulancia(int ambulanciaId) =>
      '$baseUrl/ambulancias/$ambulanciaId/ubicacion';
}
