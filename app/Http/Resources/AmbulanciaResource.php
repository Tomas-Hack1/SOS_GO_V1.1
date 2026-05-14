<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AmbulanciaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'         => $this->id,
            'placa'      => $this->placa_ambulancia,
            'nombre'     => $this->nombre_ambulancia,
            'estado'     => $this->estado_ambulancia,
            'gps_activo' => $this->gps_activo_ambulancia,
            'tipo'       => new TipoAmbulanciaResource($this->whenLoaded('tipo')),
            'estacion'   => new EstacionResource($this->whenLoaded('estacion')),
            'turnos'     => TurnoResource::collection($this->whenLoaded('turnos')),
        ];
    }
}
