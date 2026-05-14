<?php

namespace App\Http\Controllers;

use App\Http\Resources\TipoAmbulanciaResource;
use App\Models\TipoAmbulancia;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class TipoAmbulanciaController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(TipoAmbulanciaResource::collection(TipoAmbulancia::all()));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nombre_tipo_ambulancia'      => 'required|string|max:50',
            'sigla_tipo_ambulancia'       => 'required|string|max:5|unique:tipos_ambulancia,sigla_tipo_ambulancia',
            'descripcion_tipo_ambulancia' => 'nullable|string',
        ]);

        $tipo = TipoAmbulancia::create($validated);
        return response()->json(new TipoAmbulanciaResource($tipo), 201);
    }

    public function show(TipoAmbulancia $tipoAmbulancia): JsonResponse
    {
        return response()->json(new TipoAmbulanciaResource($tipoAmbulancia->load('ambulancias')));
    }

    public function update(Request $request, TipoAmbulancia $tipoAmbulancia): JsonResponse
    {
        $validated = $request->validate([
            'nombre_tipo_ambulancia'      => 'sometimes|string|max:50',
            'sigla_tipo_ambulancia'       => 'sometimes|string|max:5|unique:tipos_ambulancia,sigla_tipo_ambulancia,' . $tipoAmbulancia->id,
            'descripcion_tipo_ambulancia' => 'nullable|string',
        ]);

        $tipoAmbulancia->update($validated);
        return response()->json(new TipoAmbulanciaResource($tipoAmbulancia));
    }

    public function destroy(TipoAmbulancia $tipoAmbulancia): JsonResponse
    {
        $tipoAmbulancia->delete();
        return response()->json(['message' => 'Tipo de ambulancia eliminado correctamente']);
    }
}
