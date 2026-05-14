<?php

namespace App\Http\Controllers;

use App\Events\Broadcast\UbicacionAmbulanciaActualizada;
use App\Http\Resources\UbicacionAmbulanciaResource;
use App\Models\Ambulancia;
use App\Models\Solicitud;
use App\Models\UbicacionAmbulancia;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class UbicacionAmbulanciaController extends Controller
{
    // El paramedico reporta la posicion GPS de la ambulancia en tiempo real
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'ambulancia_id' => 'required|exists:ambulancias,id',
            'lat'           => 'required|numeric|between:-90,90',
            'lng'           => 'required|numeric|between:-180,180',
            'velocidad_kmh' => 'nullable|integer|min:0|max:300',
        ]);

        $validated['registrado_en'] = now();
        $ubicacion = UbicacionAmbulancia::create($validated);

        // Emitir por WebSocket a todas las solicitudes activas de esta ambulancia
        // La app movil escucha el canal tracking.{solicitud_id}
        $solicitudesActivas = Solicitud::where('ambulancia_id', $validated['ambulancia_id'])
            ->whereHas('historialEstados', function ($q) {
                $q->whereIn('estado_historial', ['asignada', 'en_camino', 'en_escena'])
                  ->whereRaw('id = (SELECT MAX(id) FROM historial_estados WHERE solicitud_id = solicitudes.id)');
            })
            ->pluck('id');

        foreach ($solicitudesActivas as $solicitudId) {
            UbicacionAmbulanciaActualizada::dispatch($ubicacion, $solicitudId);
        }

        return response()->json(new UbicacionAmbulanciaResource($ubicacion), 201);
    }

    // Ultima ubicacion conocida de una ambulancia
    public function ultima(Ambulancia $ambulancia): JsonResponse
    {
        $ubicacion = $ambulancia->ultimaUbicacion;

        if (!$ubicacion) {
            return response()->json(['message' => 'Sin ubicacion registrada'], 404);
        }

        return response()->json(new UbicacionAmbulanciaResource($ubicacion));
    }

    // Historial de posiciones paginado
    public function historial(Request $request, Ambulancia $ambulancia): JsonResponse
    {
        $ubicaciones = UbicacionAmbulancia::where('ambulancia_id', $ambulancia->id)
            ->orderBy('registrado_en', 'desc')
            ->paginate($request->integer('por_pagina', 50));

        return response()->json(
            UbicacionAmbulanciaResource::collection($ubicaciones)->response()->getData(true)
        );
    }
}
