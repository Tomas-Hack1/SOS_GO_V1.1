<?php

namespace App\Events\Broadcast;

use App\Models\UbicacionAmbulancia;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class UbicacionAmbulanciaActualizada implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function __construct(
        public readonly UbicacionAmbulancia $ubicacion,
        public readonly int                 $solicitudId,
    ) {}

    // Canal publico por solicitud: usuario y paramedico pueden escuchar el GPS
    public function broadcastOn(): array
    {
        return [
            new Channel('tracking.' . $this->solicitudId),
        ];
    }

    public function broadcastAs(): string
    {
        return 'ubicacion.actualizada';
    }

    public function broadcastWith(): array
    {
        return [
            'ambulancia_id' => $this->ubicacion->ambulancia_id,
            'lat'           => $this->ubicacion->lat,
            'lng'           => $this->ubicacion->lng,
            'velocidad_kmh' => $this->ubicacion->velocidad_kmh,
            'registrado_en' => $this->ubicacion->registrado_en,
            'solicitud_id'  => $this->solicitudId,
        ];
    }
}
