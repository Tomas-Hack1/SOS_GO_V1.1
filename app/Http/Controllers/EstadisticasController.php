<?php

namespace App\Http\Controllers;

use App\Models\Ambulancia;
use App\Models\Paramedico;
use App\Models\Solicitud;
use App\Models\Turno;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class EstadisticasController extends Controller
{
    // Resumen general para el dashboard administrativo
    public function resumen(): JsonResponse
    {
        $solicitudesPorEstado = DB::table('historial_estados as h1')
            ->select('h1.estado_historial', DB::raw('COUNT(*) as total'))
            ->whereRaw('h1.id = (
                SELECT MAX(h2.id) FROM historial_estados h2
                WHERE h2.solicitud_id = h1.solicitud_id
            )')
            ->groupBy('h1.estado_historial')
            ->pluck('total', 'estado_historial');

        return response()->json([
            'solicitudes' => [
                'total'   => Solicitud::count(),
                'hoy'     => Solicitud::whereDate('fecha_hora_solicitud', today())->count(),
                'por_estado' => $solicitudesPorEstado,
            ],
            'ambulancias' => [
                'total'          => Ambulancia::count(),
                'disponibles'    => Ambulancia::where('estado_ambulancia', 'disponible')->count(),
                'en_servicio'    => Ambulancia::where('estado_ambulancia', 'en_servicio')->count(),
                'mantenimiento'  => Ambulancia::where('estado_ambulancia', 'mantenimiento')->count(),
            ],
            'paramedicos' => [
                'total'         => Paramedico::count(),
                'en_turno_activo' => Turno::where('estado_turno', 'activo')->distinct('paramedico_id')->count(),
            ],
            'usuarios' => [
                'total'       => Usuario::count(),
                'registrados_hoy' => Usuario::whereDate('created_at', today())->count(),
            ],
        ]);
    }

    // Solicitudes agrupadas por tipo de emergencia
    public function porTipoEmergencia(): JsonResponse
    {
        $data = Solicitud::select('tipo_emergencia_id', DB::raw('COUNT(*) as total'))
            ->with('tipoEmergencia:id,nombre_tipo_emergencia,prioridad_tipo_emergencia')
            ->groupBy('tipo_emergencia_id')
            ->orderBy('total', 'desc')
            ->get()
            ->map(fn($s) => [
                'tipo_emergencia' => $s->tipoEmergencia?->nombre_tipo_emergencia,
                'prioridad'       => $s->tipoEmergencia?->prioridad_tipo_emergencia,
                'total'           => $s->total,
            ]);

        return response()->json($data);
    }

    // Solicitudes de los ultimos 30 dias agrupadas por dia
    public function tendencia30Dias(): JsonResponse
    {
        $data = Solicitud::select(
            DB::raw('DATE(fecha_hora_solicitud) as fecha'),
            DB::raw('COUNT(*) as total')
        )
            ->where('fecha_hora_solicitud', '>=', now()->subDays(30))
            ->groupBy('fecha')
            ->orderBy('fecha')
            ->get();

        return response()->json($data);
    }
}
