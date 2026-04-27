<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SeguimientoResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'              => $this->id,
            'estado_paciente' => $this->estado_paciente_seguimiento,
            'notas'           => $this->notas_seguimiento,
            'timestamp'       => $this->timestamp_seguimiento,
        ];
    }
}
