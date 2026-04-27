<?php

use App\Jobs\LimpiarOtpsExpirados;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Limpia codigos OTP expirados todos los dias a las 3 AM
Schedule::job(new LimpiarOtpsExpirados)->dailyAt('03:00');
