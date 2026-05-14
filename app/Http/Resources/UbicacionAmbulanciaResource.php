<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UbicacionAmbulanciaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'            => $this->id,
            'ambulancia_id' => $this->ambulancia_id,
            'lat'           => (float) $this->lat,
            'lng'           => (float) $this->lng,
            'velocidad_kmh' => $this->velocidad_kmh,
            'registrado_en' => $this->registrado_en,
        ];
    }
}
