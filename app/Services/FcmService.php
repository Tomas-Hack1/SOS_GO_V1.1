<?php

namespace App\Services;

use Illuminate\Support\Facades\Log;
use Kreait\Firebase\Contract\Messaging;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification;
use Kreait\Firebase\Exception\MessagingException;

class FcmService
{
    public function __construct(private readonly Messaging $messaging) {}

    /**
     * Envia una notificacion push a uno o varios tokens FCM.
     *
     * @param string|array $tokens  Token o lista de tokens FCM
     * @param string       $titulo  Titulo de la notificacion
     * @param string       $cuerpo  Cuerpo del mensaje
     * @param array        $data    Datos extra para la app (payload silencioso)
     */
    public function enviar(string|array $tokens, string $titulo, string $cuerpo, array $data = []): void
    {
        $tokens = (array) $tokens;

        if (empty($tokens)) {
            return;
        }

        $notification = Notification::create($titulo, $cuerpo);

        foreach ($tokens as $token) {
            try {
                $mensaje = CloudMessage::withTarget('token', $token)
                    ->withNotification($notification)
                    ->withData($data);

                $this->messaging->send($mensaje);

            } catch (MessagingException $e) {
                // Token invalido o expirado — desactivar en BD
                if (str_contains($e->getMessage(), 'registration-token-not-registered')) {
                    \App\Models\DeviceToken::where('token', $token)->update(['activo' => false]);
                }
                Log::warning('FCM error al enviar a token', [
                    'token'  => substr($token, 0, 20) . '...',
                    'error'  => $e->getMessage(),
                ]);
            }
        }
    }

    /**
     * Envia a multiples tokens en un solo request (multicast, max 500 tokens).
     */
    public function enviarMulticast(array $tokens, string $titulo, string $cuerpo, array $data = []): void
    {
        if (empty($tokens)) {
            return;
        }

        $notification = Notification::create($titulo, $cuerpo);

        $mensaje = CloudMessage::new()
            ->withNotification($notification)
            ->withData($data);

        try {
            $report = $this->messaging->sendMulticast($mensaje, $tokens);

            // Desactivar tokens invalidos
            if ($report->hasFailures()) {
                foreach ($report->failures()->getItems() as $failure) {
                    \App\Models\DeviceToken::where('token', $failure->target()->value())
                        ->update(['activo' => false]);
                }
            }
        } catch (\Throwable $e) {
            Log::error('FCM multicast error', ['error' => $e->getMessage()]);
        }
    }
}
