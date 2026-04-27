<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TipoAmbulanciaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'          => $this->id,
            'nombre'      => $this->nombre_tipo_ambulancia,
            'sigla'       => $this->sigla_tipo_ambulancia,
            'descripcion' => $this->descripcion_tipo_ambulancia,
            'ambulancias' => AmbulanciaResource::collection($this->whenLoaded('ambulancias')),
        ];
    }
}
