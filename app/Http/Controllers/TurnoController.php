<?php

namespace App\Http\Controllers;

use App\Http\Resources\TurnoResource;
use App\Models\Ambulancia;
use App\Models\Turno;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class TurnoController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(TurnoResource::collection(Turno::with(['paramedico', 'ambulancia.tipo'])->get()));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'paramedico_id'     => 'required|exists:paramedicos,id',
            'ambulancia_id'     => 'required|exists:ambulancias,id',
            'hora_inicio_turno' => 'nullable|date',
        ]);

        // Regla de negocio: la ambulancia debe estar disponible
        $ambulancia = Ambulancia::findOrFail($validated['ambulancia_id']);
        if ($ambulancia->estado_ambulancia !== 'disponible') {
            return response()->json([
                'message' => 'La ambulancia no esta disponible (estado: ' . $ambulancia->estado_ambulancia . ')',
            ], 422);
        }

        // Regla de negocio: el paramedico no puede tener dos turnos activos
        $yaEnTurno = Turno::where('paramedico_id', $validated['paramedico_id'])
            ->where('estado_turno', 'activo')
            ->exists();

        if ($yaEnTurno) {
            return response()->json([
                'message' => 'El paramedico ya tiene un turno activo. Debe finalizarlo primero.',
            ], 422);
        }

        $validated['hora_inicio_turno'] = $validated['hora_inicio_turno'] ?? now();
        $validated['estado_turno']      = 'activo';

        $turno = Turno::create($validated);
        return response()->json(new TurnoResource($turno->load(['paramedico', 'ambulancia.tipo'])), 201);
    }

    public function show(Turno $turno): JsonResponse
    {
        return response()->json(new TurnoResource($turno->load(['paramedico', 'ambulancia.tipo'])));
    }

    public function update(Request $request, Turno $turno): JsonResponse
    {
        $validated = $request->validate([
            'hora_fin_turno' => [
                'nullable', 'date',
                'after:' . $turno->hora_inicio_turno->toDateTimeString(),
            ],
            'estado_turno' => 'sometimes|in:activo,finalizado',
        ]);

        $turno->update($validated);
        return response()->json(new TurnoResource($turno->load(['paramedico', 'ambulancia.tipo'])));
    }

    public function destroy(Turno $turno): JsonResponse
    {
        // Regla de negocio: no se puede eliminar un turno activo
        if ($turno->estado_turno === 'activo') {
            return response()->json([
                'message' => 'No se puede eliminar un turno activo. Finalicelo primero.',
            ], 422);
        }

        $turno->delete();
        return response()->json(['message' => 'Turno eliminado correctamente']);
    }

    public function finalizar(Turno $turno): JsonResponse
    {
        if ($turno->estado_turno === 'finalizado') {
            return response()->json(['message' => 'El turno ya fue finalizado'], 422);
        }

        $turno->update(['hora_fin_turno' => now(), 'estado_turno' => 'finalizado']);
        return response()->json(new TurnoResource($turno->load(['paramedico', 'ambulancia.tipo'])));
    }

    public function activos(): JsonResponse
    {
        return response()->json(TurnoResource::collection(
            Turno::with(['paramedico', 'ambulancia.tipo'])->where('estado_turno', 'activo')->get()
        ));
    }
}
