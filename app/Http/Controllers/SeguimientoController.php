<?php

namespace App\Http\Controllers;

use App\Http\Resources\SeguimientoResource;
use App\Models\Seguimiento;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class SeguimientoController extends Controller
{
    public function porSolicitud(int $idSolicitud): JsonResponse
    {
        return response()->json(SeguimientoResource::collection(
            Seguimiento::where('solicitud_id', $idSolicitud)->orderBy('timestamp_seguimiento')->get()
        ));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'solicitud_id'                => 'required|exists:solicitudes,id',
            'estado_paciente_seguimiento' => 'required|in:estable,critico,fallecido',
            'notas_seguimiento'           => 'nullable|string',
        ]);

        $validated['timestamp_seguimiento'] = now();
        $seguimiento = Seguimiento::create($validated);

        return response()->json(new SeguimientoResource($seguimiento), 201);
    }

    public function show(Seguimiento $seguimiento): JsonResponse
    {
        return response()->json(new SeguimientoResource($seguimiento));
    }

    public function update(Request $request, Seguimiento $seguimiento): JsonResponse
    {
        $validated = $request->validate([
            'estado_paciente_seguimiento' => 'sometimes|in:estable,critico,fallecido',
            'notas_seguimiento'           => 'nullable|string',
        ]);

        $seguimiento->update($validated);
        return response()->json(new SeguimientoResource($seguimiento));
    }

    public function destroy(Seguimiento $seguimiento): JsonResponse
    {
        $seguimiento->delete();
        return response()->json(['message' => 'Seguimiento eliminado correctamente']);
    }
}
