class ApiConstants {
  // Emulador Android usa 10.0.2.2, dispositivo físico usa IP local (ej: 192.168.1.5)
  static const baseUrl = 'http://10.0.2.2:8000/api';
  static const broadcastingAuth = '$baseUrl/broadcasting/auth';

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
  static const solicitudes           = '$baseUrl/solicitudes';
  static const solicitudesPendientes = '$baseUrl/solicitudes/pendientes';
  static const historialEstados      = '$baseUrl/historial-estados';

  // Catálogos públicos
  static const tiposEmergencia        = '$baseUrl/tipos-emergencia';
  static const ambulanciasDisponibles = '$baseUrl/ambulancias/disponibles';
  static const tiposAmbulancia        = '$baseUrl/tipos-ambulancia';

  // Guías AP por tipo de emergencia
  static String guiasAp(int tipoEmergenciaId) =>
      '$baseUrl/tipos-emergencia/$tipoEmergenciaId/guias';

  // Rutas por usuario
  static String solicitudesPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/solicitudes';
  static String contactosPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/contactos';
  static String historialMedicoPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/historial-medico';
  static String coberturaSaludPorUsuario(int usuarioId) =>
      '$baseUrl/usuarios/$usuarioId/cobertura-salud';

  // CRUD contactos, historial, cobertura
  static const contactosEmergencia = '$baseUrl/contactos-emergencia';
  static const historialMedico     = '$baseUrl/historial-medico';
  static const coberturaSalud      = '$baseUrl/cobertura-salud';

  // Estaciones (requiere auth)
  static const estaciones = '$baseUrl/estaciones';

  // GPS ambulancia
  static const ubicaciones = '$baseUrl/ubicaciones';
  static String ubicacionAmbulancia(int ambulanciaId) =>
      '$baseUrl/ambulancias/$ambulanciaId/ubicacion';

  // Device tokens
  static const deviceTokens = '$baseUrl/device-tokens';
}
