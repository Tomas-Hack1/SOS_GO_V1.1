class ApiConstants {
  // 10.0.2.2 = localhost desde emulador Android
  // Cambiar a IP real para dispositivo físico
  static const baseUrl = 'http://10.0.2.2:8000/api';

  // Auth usuarios
  static const login    = '$baseUrl/auth/login';
  static const register = '$baseUrl/auth/register';
  static const logout   = '$baseUrl/auth/logout';
  static const me       = '$baseUrl/auth/me';

  // Auth paramédicos
  static const paramedicoLogin  = '$baseUrl/auth/paramedico/login';
  static const paramedicoLogout = '$baseUrl/auth/paramedico/logout';
  static const paramedicoMe     = '$baseUrl/auth/paramedico/me';

  // Password reset
  static const passwordSolicitar = '$baseUrl/password/solicitar';
  static const passwordVerificar = '$baseUrl/password/verificar';
  static const passwordResetear  = '$baseUrl/password/resetear';

  // Solicitudes
  static const solicitudes          = '$baseUrl/solicitudes';
  static const solicitudesPendientes= '$baseUrl/solicitudes/pendientes';

  // Catálogos
  static const tiposEmergencia        = '$baseUrl/tipos-emergencia';
  static const ambulanciasDisponibles = '$baseUrl/ambulancias/disponibles';

  // Guías AP por tipo de emergencia
  static String guiasAp(int tipoEmergenciaId) =>
      '$baseUrl/tipos-emergencia/$tipoEmergenciaId/guias';

  // Contactos de emergencia del usuario
  static const contactosEmergencia = '$baseUrl/contactos-emergencia';
  static String contactosPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/contactos';

  // Historial médico del usuario
  static const historialMedico = '$baseUrl/historial-medico';
  static String historialMedicoPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/historial-medico';

  // Solicitudes por usuario
  static String solicitudesPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/solicitudes';

  // Device tokens
  static const deviceTokens = '$baseUrl/device-tokens';

  // GPS ambulancia
  static const ubicaciones = '$baseUrl/ubicaciones';
  static String ubicacionAmbulancia(int ambulanciaId) =>
      '$baseUrl/ambulancias/$ambulanciaId/ubicacion';
}
