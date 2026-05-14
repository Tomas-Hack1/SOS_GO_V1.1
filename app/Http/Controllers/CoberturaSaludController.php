<?php

namespace App\Http\Controllers;

use App\Http\Resources\CoberturaSaludResource;
use App\Models\CoberturaSalud;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class CoberturaSaludController extends Controller
{
    public function porUsuario(int $idUsuario): JsonResponse
    {
        $cobertura = CoberturaSalud::where('usuario_id', $idUsuario)->first();

        if (!$cobertura) {
            return response()->json(['message' => 'Sin cobertura registrada'], 404);
        }

        return response()->json(new CoberturaSaludResource($cobertura));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'usuario_id'                => 'required|exists:usuarios,id',
            'eps_cobertura'             => 'nullable|string|max:100',
            'arl_cobertura'             => 'nullable|string|max:100',
            'regimen_cobertura'         => 'nullable|in:contributivo,subsidiado,especial',
            'soat_vigente_cobertura'    => 'boolean',
            'donante_organos_cobertura' => 'boolean',
            'fecha_inicio_cobertura'    => 'nullable|date',
            'fecha_fin_cobertura'       => 'nullable|date|after_or_equal:fecha_inicio_cobertura',
        ]);

        $cobertura = CoberturaSalud::updateOrCreate(
            ['usuario_id' => $validated['usuario_id']],
            $validated
        );

        return response()->json(new CoberturaSaludResource($cobertura), 201);
    }

    public function show(CoberturaSalud $coberturaSalud): JsonResponse
    {
        return response()->json(new CoberturaSaludResource($coberturaSalud));
    }

    public function update(Request $request, CoberturaSalud $coberturaSalud): JsonResponse
    {
        $validated = $request->validate([
            'eps_cobertura'             => 'nullable|string|max:100',
            'arl_cobertura'             => 'nullable|string|max:100',
            'regimen_cobertura'         => 'nullable|in:contributivo,subsidiado,especial',
            'soat_vigente_cobertura'    => 'boolean',
            'donante_organos_cobertura' => 'boolean',
            'fecha_inicio_cobertura'    => 'nullable|date',
            'fecha_fin_cobertura'       => 'nullable|date|after_or_equal:fecha_inicio_cobertura',
        ]);

        $coberturaSalud->update($validated);
        return response()->json(new CoberturaSaludResource($coberturaSalud));
    }

    public function destroy(CoberturaSalud $coberturaSalud): JsonResponse
    {
        $coberturaSalud->delete();
        return response()->json(['message' => 'Cobertura de salud eliminada correctamente']);
    }
}
