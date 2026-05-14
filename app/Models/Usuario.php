<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\Relations\MorphMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class Usuario extends Authenticatable
{
    use HasApiTokens, SoftDeletes;

    protected $table = 'usuarios';

    protected $fillable = [
        'nombre_usuario',
        'apellidos_usuario',
        'username_usuario',
        'email_usuario',
        'password_usuario',
        'tipo_doc_usuario',
        'num_doc_usuario',
        'telefono_usuario',
        'tipo_sangre_usuario',
        'foto_url_usuario',
        'rol_usuario',
    ];

    protected $hidden = [
        'password_usuario',
    ];

    protected $casts = [
        'tipo_doc_usuario'    => 'string',
        'tipo_sangre_usuario' => 'string',
        'rol_usuario'         => 'string',
    ];

    // Sobreescribir metodos de Authenticatable para campos personalizados
    public function getAuthPasswordName(): string { return 'password_usuario'; }
    public function getAuthPassword(): string     { return $this->password_usuario; }
    public function getRememberTokenName(): string { return ''; } // sin remember_token en la tabla

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function contactosEmergencia(): HasMany
    {
        return $this->hasMany(ContactoEmergencia::class, 'usuario_id');
    }

    public function historialMedico(): HasMany
    {
        return $this->hasMany(HistorialMedicoDetalle::class, 'usuario_id');
    }

    public function coberturaSalud(): HasOne
    {
        return $this->hasOne(CoberturaSalud::class, 'usuario_id');
    }

    public function solicitudes(): HasMany
    {
        return $this->hasMany(Solicitud::class, 'usuario_id');
    }

    public function deviceTokens(): MorphMany
    {
        return $this->morphMany(DeviceToken::class, 'tokenable');
    }
}
