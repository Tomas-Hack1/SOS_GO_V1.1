<?php

namespace App\Http\Controllers;

use App\Http\Resources\ParamedicoResource;
use App\Http\Resources\TurnoResource;
use App\Models\Paramedico;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Hash;

class ParamedicoController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(ParamedicoResource::collection(Paramedico::all()));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nombre_paramedico'       => 'required|string|max:100',
            'apellidos_paramedico'    => 'required|string|max:150',
            'username_paramedico'     => 'required|string|max:50|unique:paramedicos,username_paramedico',
            'password_paramedico'     => 'required|string|min:8',
            'num_licencia_paramedico' => 'required|string|max:30|unique:paramedicos,num_licencia_paramedico',
            'telefono_paramedico'     => 'required|string|max:15',
            'especialidad_paramedico' => 'nullable|string|max:100',
            'foto_url_paramedico'     => 'nullable|string|max:255',
        ]);

        $validated['password_paramedico'] = Hash::make($validated['password_paramedico']);
        $paramedico = Paramedico::create($validated);

        return response()->json(new ParamedicoResource($paramedico), 201);
    }

    public function show(Paramedico $paramedico): JsonResponse
    {
        return response()->json(new ParamedicoResource($paramedico->load(['turnos.ambulancia'])));
    }

    public function update(Request $request, Paramedico $paramedico): JsonResponse
    {
        $validated = $request->validate([
            'nombre_paramedico'       => 'sometimes|string|max:100',
            'apellidos_paramedico'    => 'sometimes|string|max:150',
            'username_paramedico'     => 'sometimes|string|max:50|unique:paramedicos,username_paramedico,' . $paramedico->id,
            'password_paramedico'     => 'sometimes|string|min:8',
            'num_licencia_paramedico' => 'sometimes|string|max:30|unique:paramedicos,num_licencia_paramedico,' . $paramedico->id,
            'telefono_paramedico'     => 'sometimes|string|max:15',
            'especialidad_paramedico' => 'nullable|string|max:100',
            'foto_url_paramedico'     => 'nullable|string|max:255',
        ]);

        if (isset($validated['password_paramedico'])) {
            $validated['password_paramedico'] = Hash::make($validated['password_paramedico']);
        }

        $paramedico->update($validated);
        return response()->json(new ParamedicoResource($paramedico));
    }

    public function destroy(Paramedico $paramedico): JsonResponse
    {
        $paramedico->delete();
        return response()->json(['message' => 'Paramedico eliminado correctamente']);
    }

    public function turnosActivos(Paramedico $paramedico): JsonResponse
    {
        $turnos = $paramedico->turnos()
            ->with('ambulancia.tipo')
            ->where('estado_turno', 'activo')
            ->get();

        return response()->json(TurnoResource::collection($turnos));
    }
}
