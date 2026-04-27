<?php

namespace App\Events;

use App\Models\Solicitud;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class SolicitudCreada
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function __construct(public readonly Solicitud $solicitud) {}
}
