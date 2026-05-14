<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class GuiaApResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'              => $this->id,
            'paso'            => $this->paso_guia,
            'instruccion'     => $this->instruccion_guia,
            'imagen_url'      => $this->imagen_url_guia,
            'video_url'       => $this->video_url_guia,
            'tipo_emergencia' => new TipoEmergenciaResource($this->whenLoaded('tipoEmergencia')),
        ];
    }
}
