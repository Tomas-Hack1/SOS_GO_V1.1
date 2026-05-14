<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UsuarioResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'             => $this->id,
            'nombre'         => $this->nombre_usuario,
            'apellidos'      => $this->apellidos_usuario,
            'nombre_completo' => $this->nombre_usuario . ' ' . $this->apellidos_usuario,
            'username'       => $this->username_usuario,
            'email'          => $this->email_usuario,
            'tipo_doc'       => $this->tipo_doc_usuario,
            'num_doc'        => $this->num_doc_usuario,
            'telefono'       => $this->telefono_usuario,
            'tipo_sangre'    => $this->tipo_sangre_usuario,
            'foto_url'       => $this->foto_url_usuario,
            'rol'            => $this->rol_usuario,
            'created_at'     => $this->created_at,
            // Relaciones (solo si fueron cargadas con ->load())
            'cobertura_salud'       => new CoberturaSaludResource($this->whenLoaded('coberturaSalud')),
            'contactos_emergencia'  => ContactoEmergenciaResource::collection($this->whenLoaded('contactosEmergencia')),
            'historial_medico'      => HistorialMedicoDetalleResource::collection($this->whenLoaded('historialMedico')),
            'solicitudes'           => SolicitudResource::collection($this->whenLoaded('solicitudes')),
        ];
    }
}
