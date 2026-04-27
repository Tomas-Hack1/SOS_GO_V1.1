<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ContactoEmergenciaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'       => $this->id,
            'nombre'   => $this->nombre_contacto,
            'telefono' => $this->telefono_contacto,
            'relacion' => $this->relacion_contacto,
        ];
    }
}
