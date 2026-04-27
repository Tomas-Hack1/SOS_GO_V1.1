<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class EstacionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'         => $this->id,
            'nombre'     => $this->nombre_estacion,
            'direccion'  => $this->direccion_estacion,
            'ciudad'     => $this->ciudad_estacion,
            'lat'        => $this->lat_estacion,
            'lng'        => $this->lng_estacion,
            'ambulancias' => AmbulanciaResource::collection($this->whenLoaded('ambulancias')),
        ];
    }
}
