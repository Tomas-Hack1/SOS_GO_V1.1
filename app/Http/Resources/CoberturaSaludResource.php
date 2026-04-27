<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CoberturaSaludResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'              => $this->id,
            'eps'             => $this->eps_cobertura,
            'arl'             => $this->arl_cobertura,
            'regimen'         => $this->regimen_cobertura,
            'soat_vigente'    => $this->soat_vigente_cobertura,
            'donante_organos' => $this->donante_organos_cobertura,
            'fecha_inicio'    => $this->fecha_inicio_cobertura,
            'fecha_fin'       => $this->fecha_fin_cobertura,
        ];
    }
}
