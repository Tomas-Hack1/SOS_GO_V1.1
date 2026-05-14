<?php

namespace App\Http\Controllers;

use App\Http\Resources\HistorialEstadoResource;
use App\Models\HistorialEstado;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class HistorialEstadoController extends Controller
{
    public function porSolicitud(int $idSolicitud): JsonResponse
    {
        return response()->json(HistorialEstadoResource::collection(
            HistorialEstado::where('solicitud_id', $idSolicitud)->orderBy('timestamp_historial')->get()
        ));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'solicitud_id'     => 'required|exists:solicitudes,id',
            'estado_historial' => 'required|in:pendiente,asignada,en_camino,en_escena,finalizada,cancelada',
        ]);

        $validated['timestamp_historial'] = now();
        $estado = HistorialEstado::create($validated);

        return response()->json(new HistorialEstadoResource($estado), 201);
    }

    public function destroy(HistorialEstado $historialEstado): JsonResponse
    {
        $historialEstado->delete();
        return response()->json(['message' => 'Registro de historial eliminado correctamente']);
    }
}
