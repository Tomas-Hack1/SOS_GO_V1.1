<?php

namespace App\Policies;

use App\Models\Solicitud;
use App\Models\Usuario;

class SolicitudPolicy
{
    // Solo el propietario de la solicitud puede verla o modificarla
    public function view(Usuario $usuario, Solicitud $solicitud): bool
    {
        return $usuario->id === $solicitud->usuario_id;
    }

    // Cualquier usuario autenticado puede crear una solicitud
    public function create(Usuario $usuario): bool
    {
        return true;
    }

    // Solo el propietario puede actualizar (ej: cancelar)
    public function update(Usuario $usuario, Solicitud $solicitud): bool
    {
        return $usuario->id === $solicitud->usuario_id;
    }

    // Solo el propietario puede eliminar
    public function delete(Usuario $usuario, Solicitud $solicitud): bool
    {
        return $usuario->id === $solicitud->usuario_id;
    }
}
