<?php

namespace App\Listeners;

use App\Events\SolicitudCreada;
use App\Models\DeviceToken;
use App\Models\Paramedico;
use App\Services\FcmService;
use Illuminate\Support\Facades\Log;

class NotificarNuevaSolicitud
{
    public function __construct(private readonly FcmService $fcm) {}

    public function handle(SolicitudCreada $event): void
    {
        $solicitud = $event->solicitud;

        // Tokens de todos los paramedicos con turno activo
        $idParamedicos = Paramedico::whereHas(
            'turnos', fn($q) => $q->where('estado_turno', 'activo')
        )->pluck('id');

        $tokens = DeviceToken::where('tokenable_type', Paramedico::class)
            ->whereIn('tokenable_id', $idParamedicos)
            ->where('activo', true)
            ->pluck('token')
            ->toArray();

        if (empty($tokens)) {
            Log::info('FCM: no hay paramedicos en turno con tokens registrados');
            return;
        }

        $this->fcm->enviarMulticast(
            $tokens,
            '🚨 Nueva solicitud SOS',
            'Se recibio una solicitud de emergencia. Ingresa para asignar.',
            [
                'solicitud_id'      => (string) $solicitud->id,
                'tipo_emergencia_id' => (string) $solicitud->tipo_emergencia_id,
                'lat'               => (string) $solicitud->lat_solicitud,
                'lng'               => (string) $solicitud->lng_solicitud,
                'tipo'              => 'nueva_solicitud',
            ]
        );
    }
}
