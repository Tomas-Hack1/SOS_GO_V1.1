class ApiConstants {
  // localhost funciona con dispositivo físico gracias a "adb reverse tcp:8000 tcp:8000"
  // Para emulador Android cambiar a: http://10.0.2.2:8000/api
  static const baseUrl = 'http://localhost:8000/api';

  // Auth
  static const login    = '$baseUrl/auth/login';
  static const register = '$baseUrl/auth/register';
  static const logout   = '$baseUrl/auth/logout';
  static const me       = '$baseUrl/auth/me';

  // Solicitudes
  static const solicitudes = '$baseUrl/solicitudes';

  // Catalogos
  static const tiposEmergencia        = '$baseUrl/tipos-emergencia';
  static const ambulanciasDisponibles = '$baseUrl/ambulancias/disponibles';

  // GPS ambulancia
  static String ubicacionAmbulancia(int ambulanciaId) =>
      '$baseUrl/ambulancias/$ambulanciaId/ubicacion';

  // Historial medico del usuario autenticado
  static const historialMedico = '$baseUrl/historial-medico';

  // Paramedico – solicitudes
  static const solicitudesPendientes = '$baseUrl/solicitudes/pendientes';
  static String aceptarSolicitud(int id)   => '$baseUrl/solicitudes/$id/aceptar';
  static String rechazarSolicitud(int id)  => '$baseUrl/solicitudes/$id/rechazar';
  static String finalizarServicio(int id)  => '$baseUrl/solicitudes/$id/finalizar';
  static String actualizarEstado(int id)   => '$baseUrl/solicitudes/$id/estado';

  // Auth paramedico (endpoint y campos distintos al usuario)
  static const paramedicoLogin  = '$baseUrl/auth/paramedico/login';
  static const paramedicoLogout = '$baseUrl/auth/paramedico/logout';
  static const paramedicoMe     = '$baseUrl/auth/paramedico/me';

  // Turnos (POST /api/turnos para crear, PATCH /api/turnos/{id}/finalizar para cerrar)
  static const turnos       = '$baseUrl/turnos';
  static const turnosActivos = '$baseUrl/turnos/activos';
  static String finalizarTurno(int id) => '$baseUrl/turnos/$id/finalizar';
}
