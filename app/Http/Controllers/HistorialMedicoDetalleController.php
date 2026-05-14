<?php

namespace App\Http\Controllers;

use App\Http\Resources\HistorialMedicoDetalleResource;
use App\Models\HistorialMedicoDetalle;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class HistorialMedicoDetalleController extends Controller
{
    public function porUsuario(int $idUsuario): JsonResponse
    {
        return response()->json(HistorialMedicoDetalleResource::collection(
            HistorialMedicoDetalle::where('usuario_id', $idUsuario)
                ->orderBy('fecha_inicio_historial', 'desc')
                ->get()
        ));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'usuario_id'             => 'required|exists:usuarios,id',
            'tipo_historial'         => 'required|in:alergia,condicion,medicamento,cirugia',
            'descripcion_historial'  => 'required|string|max:255',
            'fecha_inicio_historial' => 'nullable|date',
            'activo_historial'       => 'boolean',
        ]);

        $registro = HistorialMedicoDetalle::create($validated);
        return response()->json(new HistorialMedicoDetalleResource($registro), 201);
    }

    public function show(HistorialMedicoDetalle $historialMedicoDetalle): JsonResponse
    {
        return response()->json(new HistorialMedicoDetalleResource($historialMedicoDetalle));
    }

    public function update(Request $request, HistorialMedicoDetalle $historialMedicoDetalle): JsonResponse
    {
        $validated = $request->validate([
            'tipo_historial'         => 'sometimes|in:alergia,condicion,medicamento,cirugia',
            'descripcion_historial'  => 'sometimes|string|max:255',
            'fecha_inicio_historial' => 'nullable|date',
            'activo_historial'       => 'boolean',
        ]);

        $historialMedicoDetalle->update($validated);
        return response()->json(new HistorialMedicoDetalleResource($historialMedicoDetalle));
    }

    public function destroy(HistorialMedicoDetalle $historialMedicoDetalle): JsonResponse
    {
        $historialMedicoDetalle->delete();
        return response()->json(['message' => 'Registro medico eliminado correctamente']);
    }
}
