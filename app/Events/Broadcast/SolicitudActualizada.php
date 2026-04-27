<?php

namespace App\Events\Broadcast;

use App\Http\Resources\SolicitudResource;
use App\Models\Solicitud;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class SolicitudActualizada implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function __construct(
        public readonly Solicitud $solicitud,
        public readonly string    $estadoNuevo,
    ) {}

    // Canal privado: solo el dueño de la solicitud puede escuchar
    public function broadcastOn(): array
    {
        return [
            new PrivateChannel('solicitud.' . $this->solicitud->id),
        ];
    }

    public function broadcastAs(): string
    {
        return 'solicitud.actualizada';
    }

    public function broadcastWith(): array
    {
        return [
            'solicitud'    => new SolicitudResource($this->solicitud->load(['ambulancia.tipo', 'tipoEmergencia', 'historialEstados'])),
            'estado_nuevo' => $this->estadoNuevo,
        ];
    }
}
