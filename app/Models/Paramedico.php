<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\MorphMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class Paramedico extends Authenticatable
{
    use HasApiTokens, SoftDeletes;

    protected $table = 'paramedicos';

    protected $fillable = [
        'nombre_paramedico',
        'apellidos_paramedico',
        'username_paramedico',
        'password_paramedico',
        'num_licencia_paramedico',
        'telefono_paramedico',
        'especialidad_paramedico',
        'foto_url_paramedico',
    ];

    protected $hidden = [
        'password_paramedico',
    ];

    // Sobreescribir metodos de Authenticatable para campos personalizados
    public function getAuthPasswordName(): string { return 'password_paramedico'; }
    public function getAuthPassword(): string     { return $this->password_paramedico; }
    public function getRememberTokenName(): string { return ''; } // sin remember_token en la tabla

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function turnos(): HasMany
    {
        return $this->hasMany(Turno::class, 'paramedico_id');
    }

    public function deviceTokens(): MorphMany
    {
        return $this->morphMany(DeviceToken::class, 'tokenable');
    }
}
