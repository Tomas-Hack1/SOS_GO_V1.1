<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TipoEmergenciaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'          => $this->id,
            'nombre'      => $this->nombre_tipo_emergencia,
            'descripcion' => $this->descripcion_tipo_emergencia,
            'prioridad'   => $this->prioridad_tipo_emergencia,
            'icono_url'   => $this->icono_url_tipo_emergencia,
            'guias'       => GuiaApResource::collection($this->whenLoaded('guiasAp')),
        ];
    }
}
