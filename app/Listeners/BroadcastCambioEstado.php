<?php

namespace App\Listeners;

use App\Events\Broadcast\SolicitudActualizada;
use App\Events\SolicitudEstadoCambiado;

class BroadcastCambioEstado
{
    public function handle(SolicitudEstadoCambiado $event): void
    {
        // Emite al canal WebSocket privado de la solicitud
        // La app movil escucha: solicitud.{id} → evento solicitud.actualizada
        SolicitudActualizada::dispatch(
            $event->solicitud,
            $event->estadoNuevo,
        );
    }
}
