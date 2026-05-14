<?php

namespace App\Listeners;

use App\Events\SolicitudEstadoCambiado;
use App\Models\DeviceToken;
use App\Models\Usuario;
use App\Services\FcmService;
use Illuminate\Support\Facades\Log;

class NotificarCambioEstado
{
    private const MENSAJES = [
        'asignada'   => ['titulo' => '🚑 Ambulancia asignada',      'cuerpo' => 'Una ambulancia fue asignada a tu solicitud.'],
        'en_camino'  => ['titulo' => '🚑 En camino',                'cuerpo' => 'La ambulancia esta en camino hacia tu ubicacion.'],
        'en_escena'  => ['titulo' => '✅ Ambulancia llegó',          'cuerpo' => 'La ambulancia ha llegado a tu ubicacion.'],
        'finalizada' => ['titulo' => '✅ Solicitud finalizada',       'cuerpo' => 'Tu solicitud fue atendida. Gracias por usar SOS Go.'],
        'cancelada'  => ['titulo' => '❌ Solicitud cancelada',        'cuerpo' => 'Tu solicitud fue cancelada.'],
    ];

    public function __construct(private readonly FcmService $fcm) {}

    public function handle(SolicitudEstadoCambiado $event): void
    {
        $estadoNuevo = $event->estadoNuevo;

        if (!isset(self::MENSAJES[$estadoNuevo])) {
            return;
        }

        $solicitud = $event->solicitud;
        $msg       = self::MENSAJES[$estadoNuevo];

        $tokens = DeviceToken::where('tokenable_type', Usuario::class)
            ->where('tokenable_id', $solicitud->usuario_id)
            ->where('activo', true)
            ->pluck('token')
            ->toArray();

        if (empty($tokens)) {
            Log::info('FCM: usuario sin tokens registrados', ['usuario_id' => $solicitud->usuario_id]);
            return;
        }

        $this->fcm->enviarMulticast($tokens, $msg['titulo'], $msg['cuerpo'], [
            'solicitud_id' => (string) $solicitud->id,
            'estado'       => $estadoNuevo,
            'tipo'         => 'cambio_estado',
        ]);
    }
}
