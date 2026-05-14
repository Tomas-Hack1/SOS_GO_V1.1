<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\AuthParamedicoController;
use App\Http\Controllers\AmbulanciaController;
use App\Http\Controllers\CoberturaSaludController;
use App\Http\Controllers\ContactoEmergenciaController;
use App\Http\Controllers\DeviceTokenController;
use App\Http\Controllers\EstacionController;
use App\Http\Controllers\EstadisticasController;
use App\Http\Controllers\GuiaApController;
use App\Http\Controllers\HistorialEstadoController;
use App\Http\Controllers\HistorialMedicoDetalleController;
use App\Http\Controllers\ParamedicoController;
use App\Http\Controllers\PasswordResetController;
use App\Http\Controllers\SolicitudAmbulanciaController;
use App\Http\Controllers\SeguimientoController;
use App\Http\Controllers\TipoAmbulanciaController;
use App\Http\Controllers\TipoEmergenciaController;
use App\Http\Controllers\TurnoController;
use App\Http\Controllers\UbicacionAmbulanciaController;
use App\Http\Controllers\UploadController;
use App\Http\Controllers\UsuarioController;

/*
|--------------------------------------------------------------------------
| API Routes - SOS Go v1
|--------------------------------------------------------------------------
*/

// ── Autenticacion publica — 10 intentos/min por IP ───────────────────────
Route::middleware('throttle:auth')->prefix('auth')->group(function () {
    Route::post('register',         [AuthController::class,           'register']);
    Route::post('login',            [AuthController::class,           'login']);
    Route::post('paramedico/login', [AuthParamedicoController::class, 'login']);
});

// ── Recuperacion de contrasena — 5 intentos/min por IP ───────────────────
Route::middleware('throttle:5,1')->prefix('password')->group(function () {
    Route::post('solicitar', [PasswordResetController::class, 'solicitar']);
    Route::post('verificar', [PasswordResetController::class, 'verificar']);
    Route::post('resetear',  [PasswordResetController::class, 'resetear']);
});

// ── Rutas publicas de consulta ────────────────────────────────────────────
Route::get('tipos-ambulancia',                          [TipoAmbulanciaController::class, 'index']);
Route::get('tipos-emergencia',                          [TipoEmergenciaController::class, 'index']);
Route::get('tipos-emergencia/{tipoEmergencia}',         [TipoEmergenciaController::class, 'show']);
Route::get('tipos-emergencia/{idTipoEmergencia}/guias', [GuiaApController::class,          'porTipoEmergencia']);
Route::get('ambulancias/disponibles',                   [AmbulanciaController::class,      'disponibles']);

// ── Rutas protegidas — 120 req/min autenticado ────────────────────────────
Route::middleware(['auth:sanctum', 'throttle:api'])->group(function () {

    // Sesion
    Route::post('auth/logout',            [AuthController::class,           'logout']);
    Route::get('auth/me',                 [AuthController::class,           'me']);
    Route::post('auth/paramedico/logout', [AuthParamedicoController::class, 'logout']);
    Route::get('auth/paramedico/me',      [AuthParamedicoController::class, 'me']);

    // Subida de foto de perfil (usuario o paramedico autenticado)
    Route::post('perfil/foto', [UploadController::class, 'fotoPerfil']);

    // Device tokens para push notifications
    Route::post('device-tokens',           [DeviceTokenController::class, 'store']);
    Route::delete('device-tokens/{token}', [DeviceTokenController::class, 'destroy']);

    // ── Usuarios ──────────────────────────────────────────────────────────
    Route::get('usuarios/{usuario}/perfil', [UsuarioController::class, 'perfil']);
    Route::apiResource('usuarios', UsuarioController::class);

    // ── Datos personales del usuario ──────────────────────────────────────
    Route::get('usuarios/{idUsuario}/contactos',       [ContactoEmergenciaController::class,   'porUsuario']);
    Route::get('usuarios/{idUsuario}/historial-medico',[HistorialMedicoDetalleController::class,'porUsuario']);
    Route::get('usuarios/{idUsuario}/cobertura-salud', [CoberturaSaludController::class,        'porUsuario']);
    Route::get('usuarios/{idUsuario}/solicitudes',     [SolicitudAmbulanciaController::class,   'porUsuario']);

    Route::apiResource('contactos-emergencia', ContactoEmergenciaController::class)
        ->except(['index'])
        ->parameters(['contactos-emergencia' => 'contactoEmergencia']);

    Route::apiResource('historial-medico', HistorialMedicoDetalleController::class)
        ->except(['index'])
        ->parameters(['historial-medico' => 'historialMedicoDetalle']);

    Route::apiResource('cobertura-salud', CoberturaSaludController::class)
        ->except(['index'])
        ->parameters(['cobertura-salud' => 'coberturaSalud']);

    // ── Catalogos (admin) ─────────────────────────────────────────────────
    Route::apiResource('tipos-ambulancia', TipoAmbulanciaController::class)
        ->except(['index'])
        ->parameters(['tipos-ambulancia' => 'tipoAmbulancia']);

    Route::apiResource('tipos-emergencia', TipoEmergenciaController::class)
        ->except(['index', 'show'])
        ->parameters(['tipos-emergencia' => 'tipoEmergencia']);

    Route::apiResource('guias', GuiaApController::class)
        ->except(['index'])
        ->parameters(['guias' => 'guiaAp']);

    // ── Estaciones y ambulancias ──────────────────────────────────────────
    Route::apiResource('estaciones', EstacionController::class);
    Route::apiResource('ambulancias', AmbulanciaController::class);

    // GPS tracking de ambulancias
    Route::post('ubicaciones',                              [UbicacionAmbulanciaController::class, 'store']);
    Route::get('ambulancias/{ambulancia}/ubicacion',        [UbicacionAmbulanciaController::class, 'ultima']);
    Route::get('ambulancias/{ambulancia}/ubicaciones',      [UbicacionAmbulanciaController::class, 'historial']);

    // ── Paramedicos y turnos ──────────────────────────────────────────────
    Route::get('paramedicos/{paramedico}/turnos-activos', [ParamedicoController::class, 'turnosActivos']);
    Route::apiResource('paramedicos', ParamedicoController::class);

    Route::get('turnos/activos',             [TurnoController::class, 'activos']);
    Route::patch('turnos/{turno}/finalizar', [TurnoController::class, 'finalizar']);
    Route::apiResource('turnos', TurnoController::class);

    // ── Solicitudes de ambulancia ─────────────────────────────────────────
    Route::get('solicitudes/pendientes', [SolicitudAmbulanciaController::class, 'pendientes']);
    // POST con rate limit SOS: 5 solicitudes/min por usuario
    Route::post('solicitudes', [SolicitudAmbulanciaController::class, 'store'])->middleware('throttle:sos');
    Route::apiResource('solicitudes', SolicitudAmbulanciaController::class)
        ->except(['store'])
        ->parameters(['solicitudes' => 'solicitud']); // fuerza {solicitud} en lugar del inglés {solicitude}

    // Seguimiento y estados de solicitudes
    Route::get('solicitudes/{idSolicitud}/seguimientos',    [SeguimientoController::class,      'porSolicitud']);
    Route::get('solicitudes/{idSolicitud}/historial-estados',[HistorialEstadoController::class, 'porSolicitud']);
    Route::apiResource('seguimientos', SeguimientoController::class)->except(['index']);
    Route::post('historial-estados',                        [HistorialEstadoController::class, 'store']);
    Route::delete('historial-estados/{historialEstado}',    [HistorialEstadoController::class, 'destroy']);

    // ── Estadisticas / Dashboard ──────────────────────────────────────────
    Route::prefix('estadisticas')->group(function () {
        Route::get('resumen',             [EstadisticasController::class, 'resumen']);
        Route::get('por-tipo-emergencia', [EstadisticasController::class, 'porTipoEmergencia']);
        Route::get('tendencia-30-dias',   [EstadisticasController::class, 'tendencia30Dias']);
    });

    // ── Rutas exclusivas para paramedicos ─────────────────────────────────
    Route::middleware('es.paramedico')->group(function () {
        Route::post('ubicaciones', [UbicacionAmbulanciaController::class, 'store']);
    });
});
