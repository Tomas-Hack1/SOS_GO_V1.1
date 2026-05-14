<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SolicitudResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'               => $this->id,
            'lat'              => (float) $this->lat_solicitud,
            'lng'              => (float) $this->lng_solicitud,
            'notas'            => $this->notas_solicitud,
            'es_para_otro'     => $this->es_para_otro_solicitud,
            'tiempo_estimado'  => $this->tiempo_estimado_solicitud,
            'fecha_hora'       => $this->fecha_hora_solicitud,
            // Estado actual: ultimo registro del historial
            'estado_actual'    => $this->whenLoaded('historialEstados', function () {
                return $this->historialEstados->last()?->estado_historial ?? 'pendiente';
            }),
            // Relaciones
            'usuario'          => new UsuarioResource($this->whenLoaded('usuario')),
            'ambulancia'       => new AmbulanciaResource($this->whenLoaded('ambulancia')),
            'tipo_emergencia'  => new TipoEmergenciaResource($this->whenLoaded('tipoEmergencia')),
            'seguimientos'     => SeguimientoResource::collection($this->whenLoaded('seguimientos')),
            'historial_estados' => HistorialEstadoResource::collection($this->whenLoaded('historialEstados')),
        ];
    }
}
