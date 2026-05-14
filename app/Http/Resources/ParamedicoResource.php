<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ParamedicoResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'           => $this->id,
            'nombre'       => $this->nombre_paramedico,
            'apellidos'    => $this->apellidos_paramedico,
            'username'     => $this->username_paramedico,
            'num_licencia' => $this->num_licencia_paramedico,
            'telefono'     => $this->telefono_paramedico,
            'especialidad' => $this->especialidad_paramedico,
            'foto_url'     => $this->foto_url_paramedico,
            'turnos'       => TurnoResource::collection($this->whenLoaded('turnos')),
        ];
    }
}
