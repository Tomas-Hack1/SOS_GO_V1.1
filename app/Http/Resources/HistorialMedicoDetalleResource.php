<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class HistorialMedicoDetalleResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'          => $this->id,
            'tipo'        => $this->tipo_historial,
            'descripcion' => $this->descripcion_historial,
            'fecha_inicio' => $this->fecha_inicio_historial,
            'activo'      => $this->activo_historial,
        ];
    }
}
