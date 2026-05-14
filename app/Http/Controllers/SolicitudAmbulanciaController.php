<?php

namespace App\Http\Controllers;

use App\Events\SolicitudCreada;
use App\Events\SolicitudEstadoCambiado;
use App\Http\Resources\SolicitudResource;
use App\Models\Ambulancia;
use App\Models\HistorialEstado;
use App\Models\Solicitud;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class SolicitudAmbulanciaController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = Solicitud::with([
            'usuario', 'ambulancia.tipo', 'ambulancia.estacion',
            'tipoEmergencia', 'historialEstados',
        ]);

        if ($request->filled('tipo_emergencia_id')) {
            $query->where('tipo_emergencia_id', $request->tipo_emergencia_id);
        }
        if ($request->filled('ambulancia_id')) {
            $query->where('ambulancia_id', $request->ambulancia_id);
        }
        if ($request->filled('desde')) {
            $query->where('fecha_hora_solicitud', '>=', $request->desde);
        }
        if ($request->filled('hasta')) {
            $query->where('fecha_hora_solicitud', '<=', $request->hasta);
        }

        $solicitudes = $query->orderBy('fecha_hora_solicitud', 'desc')
            ->paginate($request->integer('por_pagina', 20));

        return response()->json(SolicitudResource::collection($solicitudes)->response()->getData(true));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'usuario_id'             => 'required|exists:usuarios,id',
            'tipo_emergencia_id'     => 'required|exists:tipos_emergencia,id',
            'lat_solicitud'          => 'required|numeric|between:-90,90',
            'lng_solicitud'          => 'required|numeric|between:-180,180',
            'notas_solicitud'        => 'nullable|string',
            'es_para_otro_solicitud' => 'boolean',
        ]);

        $validated['fecha_hora_solicitud'] = now();
        $solicitud = Solicitud::create($validated);

        HistorialEstado::create([
            'solicitud_id'        => $solicitud->id,
            'estado_historial'    => 'pendiente',
            'timestamp_historial' => now(),
        ]);

        // Disparar evento: notifica a paramedicos en turno activo
        // El try-catch previene que un fallo en FCM (sin credenciales Firebase)
        // aborte la solicitud ya creada correctamente en BD.
        try {
            SolicitudCreada::dispatch($solicitud->load(['usuario', 'tipoEmergencia']));
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('SolicitudCreada event failed: '.$e->getMessage());
        }

        return response()->json(
            new SolicitudResource($solicitud->load(['usuario', 'tipoEmergencia', 'historialEstados'])),
            201
        );
    }

    public function show(Request $request, Solicitud $solicitud): JsonResponse
    {
        if ($request->user() instanceof Usuario) {
            $this->authorize('view', $solicitud);
        }

        return response()->json(new SolicitudResource($solicitud->load([
            'usuario', 'ambulancia.tipo', 'ambulancia.estacion',
            'tipoEmergencia', 'seguimientos', 'historialEstados',
        ])));
    }

    public function update(Request $request, Solicitud $solicitud): JsonResponse
    {
        if ($request->user() instanceof Usuario) {
            $this->authorize('update', $solicitud);
        }

        $validated = $request->validate([
            'ambulancia_id'             => 'nullable|exists:ambulancias,id',
            'tipo_emergencia_id'        => 'sometimes|exists:tipos_emergencia,id',
            'lat_solicitud'             => 'sometimes|numeric|between:-90,90',
            'lng_solicitud'             => 'sometimes|numeric|between:-180,180',
            'notas_solicitud'           => 'nullable|string',
            'tiempo_estimado_solicitud' => 'nullable|integer|min:1',
            'estado_historial'          => 'sometimes|in:pendiente,asignada,en_camino,en_escena,finalizada,cancelada',
        ]);

        // Regla de negocio: si se asigna ambulancia, debe estar disponible
        if (!empty($validated['ambulancia_id'])) {
            $ambulancia = Ambulancia::findOrFail($validated['ambulancia_id']);
            if ($ambulancia->estado_ambulancia !== 'disponible') {
                return response()->json([
                    'message' => 'La ambulancia seleccionada no esta disponible (estado: ' . $ambulancia->estado_ambulancia . ')',
                ], 422);
            }
        }

        // Capturar estado anterior antes de actualizar
        $estadoAnterior = $solicitud->historialEstados()->latest()->value('estado_historial') ?? 'pendiente';

        // Si viene un nuevo estado, registrarlo en el historial y disparar evento
        if (isset($validated['estado_historial'])) {
            $estadoNuevo = $validated['estado_historial'];

            HistorialEstado::create([
                'solicitud_id'        => $solicitud->id,
                'estado_historial'    => $estadoNuevo,
                'timestamp_historial' => now(),
            ]);

            unset($validated['estado_historial']);

            // Actualizar modelo con los datos de la solicitud antes de disparar el evento
            $solicitud->update($validated);
            $solicitud->refresh();

            // Disparar evento: actualiza estado ambulancia + envía notificación push
            try {
                SolicitudEstadoCambiado::dispatch($solicitud, $estadoAnterior, $estadoNuevo);
            } catch (\Throwable $e) {
                \Illuminate\Support\Facades\Log::warning('SolicitudEstadoCambiado event failed: '.$e->getMessage());
            }
        } else {
            $solicitud->update($validated);
        }

        return response()->json(new SolicitudResource($solicitud->load([
            'usuario', 'ambulancia.tipo', 'tipoEmergencia', 'historialEstados',
        ])));
    }

    public function destroy(Request $request, Solicitud $solicitud): JsonResponse
    {
        if ($request->user() instanceof Usuario) {
            $this->authorize('delete', $solicitud);
        }

        // Regla de negocio: no se puede eliminar una solicitud en curso
        $estadoActual = $solicitud->historialEstados()->latest()->value('estado_historial');
        if (in_array($estadoActual, ['asignada', 'en_camino', 'en_escena'])) {
            return response()->json([
                'message' => 'No se puede eliminar una solicitud que esta en curso. Cancélela primero.',
            ], 422);
        }

        $solicitud->delete();
        return response()->json(['message' => 'Solicitud eliminada correctamente']);
    }

    public function porUsuario(Request $request, int $idUsuario): JsonResponse
    {
        $solicitudes = Solicitud::with(['ambulancia.tipo', 'tipoEmergencia', 'historialEstados'])
            ->where('usuario_id', $idUsuario)
            ->orderBy('fecha_hora_solicitud', 'desc')
            ->paginate($request->integer('por_pagina', 20));

        return response()->json(SolicitudResource::collection($solicitudes)->response()->getData(true));
    }

    public function pendientes(Request $request): JsonResponse
    {
        $solicitudes = Solicitud::with(['usuario', 'tipoEmergencia', 'historialEstados'])
            ->whereDoesntHave('historialEstados', function ($q) {
                $q->whereIn('estado_historial', ['asignada', 'en_camino', 'en_escena', 'finalizada', 'cancelada']);
            })
            ->orderBy('fecha_hora_solicitud', 'asc')
            ->paginate($request->integer('por_pagina', 20));

        return response()->json(SolicitudResource::collection($solicitudes)->response()->getData(true));
    }
}
