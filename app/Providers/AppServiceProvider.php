<?php

namespace App\Providers;

use App\Events\SolicitudCreada;
use App\Events\SolicitudEstadoCambiado;
use App\Listeners\ActualizarEstadoAmbulancia;
use App\Listeners\BroadcastCambioEstado;
use App\Listeners\NotificarCambioEstado;
use App\Listeners\NotificarNuevaSolicitud;
use App\Models\ContactoEmergencia;
use App\Models\Solicitud;
use App\Models\Usuario;
use App\Policies\ContactoEmergenciaPolicy;
use App\Policies\SolicitudPolicy;
use App\Policies\UsuarioPolicy;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void {}

    public function boot(): void
    {
        $this->registrarPolicies();
        $this->registrarEventos();
        $this->configurarRateLimiting();
    }

    private function registrarPolicies(): void
    {
        Gate::policy(Solicitud::class,          SolicitudPolicy::class);
        Gate::policy(Usuario::class,            UsuarioPolicy::class);
        Gate::policy(ContactoEmergencia::class, ContactoEmergenciaPolicy::class);
    }

    private function registrarEventos(): void
    {
        Event::listen(SolicitudCreada::class, NotificarNuevaSolicitud::class);

        Event::listen(SolicitudEstadoCambiado::class, [
            ActualizarEstadoAmbulancia::class,
            NotificarCambioEstado::class,
            BroadcastCambioEstado::class,
        ]);
    }

    private function configurarRateLimiting(): void
    {
        RateLimiter::for('auth', fn(Request $r) => Limit::perMinute(10)->by($r->ip()));

        RateLimiter::for('sos', fn(Request $r) => Limit::perMinute(5)->by($r->user()?->id ?? $r->ip()));

        RateLimiter::for('api', fn(Request $r) => $r->user()
            ? Limit::perMinute(120)->by($r->user()->id)
            : Limit::perMinute(30)->by($r->ip())
        );
    }
}
