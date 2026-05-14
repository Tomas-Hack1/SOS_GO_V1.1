<?php

namespace App\Listeners;

use App\Events\SolicitudEstadoCambiado;

class ActualizarEstadoAmbulancia
{
    // Estados que indican que la ambulancia está activamente respondiendo
    private const ESTADOS_EN_SERVICIO = ['asignada', 'en_camino', 'en_escena'];

    // Estados que liberan la ambulancia
    private const ESTADOS_LIBERA = ['finalizada', 'cancelada'];

    public function handle(SolicitudEstadoCambiado $event): void
    {
        $solicitud = $event->solicitud;

        if ($solicitud->ambulancia_id === null) {
            return;
        }

        $ambulancia = $solicitud->ambulancia;

        if ($ambulancia === null) {
            return;
        }

        if (in_array($event->estadoNuevo, self::ESTADOS_EN_SERVICIO)) {
            $ambulancia->update(['estado_ambulancia' => 'en_servicio']);
            return;
        }

        if (in_array($event->estadoNuevo, self::ESTADOS_LIBERA)) {
            // Solo libera si no tiene otras solicitudes activas
            $tieneOtrasSolicitudesActivas = $ambulancia->solicitudes()
                ->whereHas('historialEstados', function ($q) {
                    $q->whereIn('estado_historial', self::ESTADOS_EN_SERVICIO)
                      ->whereRaw('id = (SELECT MAX(id) FROM historial_estados WHERE solicitud_id = solicitudes.id)');
                })
                ->where('id', '!=', $solicitud->id)
                ->exists();

            if (!$tieneOtrasSolicitudesActivas) {
                $ambulancia->update(['estado_ambulancia' => 'disponible']);
            }
        }
    }
}
