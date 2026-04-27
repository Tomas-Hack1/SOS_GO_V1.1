<?php

namespace App\Policies;

use App\Models\Usuario;

class UsuarioPolicy
{
    // Un usuario solo puede ver su propio perfil
    public function view(Usuario $authUsuario, Usuario $usuario): bool
    {
        return $authUsuario->id === $usuario->id;
    }

    // Un usuario solo puede modificar su propio perfil
    public function update(Usuario $authUsuario, Usuario $usuario): bool
    {
        return $authUsuario->id === $usuario->id;
    }

    // Un usuario solo puede eliminar su propia cuenta
    public function delete(Usuario $authUsuario, Usuario $usuario): bool
    {
        return $authUsuario->id === $usuario->id;
    }
}
