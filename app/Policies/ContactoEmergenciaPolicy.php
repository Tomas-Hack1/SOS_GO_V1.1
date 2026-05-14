<?php

namespace App\Policies;

use App\Models\ContactoEmergencia;
use App\Models\Usuario;

class ContactoEmergenciaPolicy
{
    public function modify(Usuario $usuario, ContactoEmergencia $contacto): bool
    {
        return $usuario->id === $contacto->usuario_id;
    }
}
