<?php

namespace App\Http\Controllers;

use App\Http\Resources\EstacionResource;
use App\Models\Estacion;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class EstacionController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(EstacionResource::collection(Estacion::with('ambulancias')->get()));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nombre_estacion'    => 'required|string|max:100',
            'direccion_estacion' => 'required|string|max:200',
            'ciudad_estacion'    => 'required|string|max:80',
            'lat_estacion'       => 'required|numeric|between:-90,90',
            'lng_estacion'       => 'required|numeric|between:-180,180',
        ]);

        $estacion = Estacion::create($validated);
        return response()->json(new EstacionResource($estacion), 201);
    }

    public function show(Estacion $estacion): JsonResponse
    {
        return response()->json(new EstacionResource($estacion->load(['ambulancias.tipo'])));
    }

    public function update(Request $request, Estacion $estacion): JsonResponse
    {
        $validated = $request->validate([
            'nombre_estacion'    => 'sometimes|string|max:100',
            'direccion_estacion' => 'sometimes|string|max:200',
            'ciudad_estacion'    => 'sometimes|string|max:80',
            'lat_estacion'       => 'sometimes|numeric|between:-90,90',
            'lng_estacion'       => 'sometimes|numeric|between:-180,180',
        ]);

        $estacion->update($validated);
        return response()->json(new EstacionResource($estacion));
    }

    public function destroy(Estacion $estacion): JsonResponse
    {
        $estacion->delete();
        return response()->json(['message' => 'Estacion eliminada correctamente']);
    }
}
