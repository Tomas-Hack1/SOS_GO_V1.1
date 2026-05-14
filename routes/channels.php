<?php

use App\Models\Solicitud;
use Illuminate\Support\Facades\Broadcast;

/*
|--------------------------------------------------------------------------
| Broadcast Channels - SOS Go
|--------------------------------------------------------------------------
|
| Canal privado: solicitud.{id}
|   Solo el dueño de la solicitud puede escuchar actualizaciones de estado.
|   La app movil se suscribe a este canal cuando el usuario tiene una solicitud activa.
|
| Canal publico: tracking.{solicitudId}
|   Cualquiera con el ID de la solicitud puede ver el GPS en tiempo real.
|   (El usuario ve la ambulancia moverse en el mapa)
|
*/

// Canal privado de solicitud — solo el usuario dueño puede escuchar
Broadcast::channel('solicitud.{solicitudId}', function ($user, int $solicitudId) {
    $solicitud = Solicitud::find($solicitudId);
    return $solicitud && $solicitud->usuario_id === $user->id;
});

// Canal de tracking GPS — publico (sin autenticacion)
// La app abre este canal cuando la solicitud pasa a estado "asignada"
Broadcast::channel('tracking.{solicitudId}', function () {
    return true; // publico
});
