<?php

namespace App\Jobs;

use App\Models\CodigoOtp;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class LimpiarOtpsExpirados implements ShouldQueue
{
    use Queueable;

    public function handle(): void
    {
        // Elimina OTPs expirados o ya usados con mas de 24 horas
        CodigoOtp::where(function ($q) {
            $q->where('expira_en', '<', now())
              ->orWhere('usado', true);
        })
        ->where('created_at', '<', now()->subDay())
        ->delete();
    }
}
