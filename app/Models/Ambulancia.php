<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class Ambulancia extends Model
{
    use SoftDeletes;
    protected $table = 'ambulancias';

    protected $fillable = [
        'tipo_id',
        'estacion_id',
        'placa_ambulancia',
        'nombre_ambulancia',
        'estado_ambulancia',
        'gps_activo_ambulancia',
    ];

    protected $casts = [
        'gps_activo_ambulancia' => 'boolean',
        'estado_ambulancia'     => 'string',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function tipo(): BelongsTo
    {
        return $this->belongsTo(TipoAmbulancia::class, 'tipo_id');
    }

    public function estacion(): BelongsTo
    {
        return $this->belongsTo(Estacion::class, 'estacion_id');
    }

    public function turnos(): HasMany
    {
        return $this->hasMany(Turno::class, 'ambulancia_id');
    }

    public function solicitudes(): HasMany
    {
        return $this->hasMany(Solicitud::class, 'ambulancia_id');
    }

    public function ubicaciones(): HasMany
    {
        return $this->hasMany(UbicacionAmbulancia::class, 'ambulancia_id');
    }

    public function ultimaUbicacion(): HasOne
    {
        return $this->hasOne(UbicacionAmbulancia::class, 'ambulancia_id')
            ->latestOfMany('registrado_en');
    }
}
