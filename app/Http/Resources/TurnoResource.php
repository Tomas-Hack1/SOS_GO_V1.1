<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TurnoResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'           => $this->id,
            'hora_inicio'  => $this->hora_inicio_turno,
            'hora_fin'     => $this->hora_fin_turno,
            'estado'       => $this->estado_turno,
            'paramedico'   => new ParamedicoResource($this->whenLoaded('paramedico')),
            'ambulancia'   => new AmbulanciaResource($this->whenLoaded('ambulancia')),
        ];
    }
}
