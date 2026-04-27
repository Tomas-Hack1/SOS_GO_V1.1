<?php

namespace App\Http\Controllers;

use App\Http\Resources\TipoEmergenciaResource;
use App\Models\TipoEmergencia;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class TipoEmergenciaController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(
            TipoEmergenciaResource::collection(TipoEmergencia::orderBy('prioridad_tipo_emergencia')->get())
        );
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nombre_tipo_emergencia'      => 'required|string|max:100|unique:tipos_emergencia,nombre_tipo_emergencia',
            'descripcion_tipo_emergencia' => 'nullable|string',
            'prioridad_tipo_emergencia'   => 'required|integer|min:1|max:5',
            'icono_url_tipo_emergencia'   => 'nullable|string|max:255',
        ]);

        $tipo = TipoEmergencia::create($validated);
        return response()->json(new TipoEmergenciaResource($tipo), 201);
    }

    public function show(TipoEmergencia $tipoEmergencia): JsonResponse
    {
        return response()->json(new TipoEmergenciaResource(
            $tipoEmergencia->load(['guiasAp' => fn($q) => $q->orderBy('paso_guia')])
        ));
    }

    public function update(Request $request, TipoEmergencia $tipoEmergencia): JsonResponse
    {
        $validated = $request->validate([
            'nombre_tipo_emergencia'      => 'sometimes|string|max:100|unique:tipos_emergencia,nombre_tipo_emergencia,' . $tipoEmergencia->id,
            'descripcion_tipo_emergencia' => 'nullable|string',
            'prioridad_tipo_emergencia'   => 'sometimes|integer|min:1|max:5',
            'icono_url_tipo_emergencia'   => 'nullable|string|max:255',
        ]);

        $tipoEmergencia->update($validated);
        return response()->json(new TipoEmergenciaResource($tipoEmergencia));
    }

    public function destroy(TipoEmergencia $tipoEmergencia): JsonResponse
    {
        $tipoEmergencia->delete();
        return response()->json(['message' => 'Tipo de emergencia eliminado correctamente']);
    }
}
