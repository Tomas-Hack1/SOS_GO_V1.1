<?php

namespace App\Http\Controllers;

use App\Http\Resources\AmbulanciaResource;
use App\Models\Ambulancia;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class AmbulanciaController extends Controller
{
    public function index(): JsonResponse
    {
        $ambulancias = Ambulancia::with(['tipo', 'estacion'])->get();
        return response()->json(AmbulanciaResource::collection($ambulancias));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'tipo_id'               => 'required|exists:tipos_ambulancia,id',
            'estacion_id'           => 'required|exists:estaciones,id',
            'placa_ambulancia'      => 'required|string|max:10|unique:ambulancias,placa_ambulancia',
            'nombre_ambulancia'     => 'required|string|max:100',
            'estado_ambulancia'     => 'required|in:disponible,en_servicio,mantenimiento',
            'gps_activo_ambulancia' => 'boolean',
        ]);

        $ambulancia = Ambulancia::create($validated);
        return response()->json(new AmbulanciaResource($ambulancia->load(['tipo', 'estacion'])), 201);
    }

    public function show(Ambulancia $ambulancia): JsonResponse
    {
        return response()->json(new AmbulanciaResource($ambulancia->load(['tipo', 'estacion', 'turnos.paramedico'])));
    }

    public function update(Request $request, Ambulancia $ambulancia): JsonResponse
    {
        $validated = $request->validate([
            'tipo_id'               => 'sometimes|exists:tipos_ambulancia,id',
            'estacion_id'           => 'sometimes|exists:estaciones,id',
            'placa_ambulancia'      => 'sometimes|string|max:10|unique:ambulancias,placa_ambulancia,' . $ambulancia->id,
            'nombre_ambulancia'     => 'sometimes|string|max:100',
            'estado_ambulancia'     => 'sometimes|in:disponible,en_servicio,mantenimiento',
            'gps_activo_ambulancia' => 'boolean',
        ]);

        $ambulancia->update($validated);
        return response()->json(new AmbulanciaResource($ambulancia->load(['tipo', 'estacion'])));
    }

    public function destroy(Ambulancia $ambulancia): JsonResponse
    {
        $ambulancia->delete();
        return response()->json(['message' => 'Ambulancia eliminada correctamente']);
    }

    public function disponibles(): JsonResponse
    {
        $ambulancias = Ambulancia::with(['tipo', 'estacion'])
            ->where('estado_ambulancia', 'disponible')
            ->get();
        return response()->json(AmbulanciaResource::collection($ambulancias));
    }
}
