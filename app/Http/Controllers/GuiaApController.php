<?php

namespace App\Http\Controllers;

use App\Http\Resources\GuiaApResource;
use App\Models\GuiaAp;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class GuiaApController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(GuiaApResource::collection(
            GuiaAp::with('tipoEmergencia')->orderBy('tipo_emergencia_id')->orderBy('paso_guia')->get()
        ));
    }

    public function porTipoEmergencia(int $idTipoEmergencia): JsonResponse
    {
        return response()->json(GuiaApResource::collection(
            GuiaAp::where('tipo_emergencia_id', $idTipoEmergencia)->orderBy('paso_guia')->get()
        ));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'tipo_emergencia_id' => 'required|exists:tipos_emergencia,id',
            'paso_guia'          => 'required|integer|min:1',
            'instruccion_guia'   => 'required|string',
            'imagen_url_guia'    => 'nullable|string|max:255',
            'video_url_guia'     => 'nullable|string|max:255',
        ]);

        $guia = GuiaAp::create($validated);
        return response()->json(new GuiaApResource($guia->load('tipoEmergencia')), 201);
    }

    public function show(GuiaAp $guiaAp): JsonResponse
    {
        return response()->json(new GuiaApResource($guiaAp->load('tipoEmergencia')));
    }

    public function update(Request $request, GuiaAp $guiaAp): JsonResponse
    {
        $validated = $request->validate([
            'tipo_emergencia_id' => 'sometimes|exists:tipos_emergencia,id',
            'paso_guia'          => 'sometimes|integer|min:1',
            'instruccion_guia'   => 'sometimes|string',
            'imagen_url_guia'    => 'nullable|string|max:255',
            'video_url_guia'     => 'nullable|string|max:255',
        ]);

        $guiaAp->update($validated);
        return response()->json(new GuiaApResource($guiaAp));
    }

    public function destroy(GuiaAp $guiaAp): JsonResponse
    {
        $guiaAp->delete();
        return response()->json(['message' => 'Guia eliminada correctamente']);
    }
}
