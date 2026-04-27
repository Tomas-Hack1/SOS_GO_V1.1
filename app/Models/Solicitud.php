<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Solicitud extends Model
{
    use SoftDeletes;
    protected $table = 'solicitudes';

    protected $fillable = [
        'usuario_id',
        'ambulancia_id',
        'tipo_emergencia_id',
        'lat_solicitud',
        'lng_solicitud',
        'notas_solicitud',
        'es_para_otro_solicitud',
        'tiempo_estimado_solicitud',
        'fecha_hora_solicitud',
    ];

    protected $casts = [
        'lat_solicitud'           => 'decimal:7',
        'lng_solicitud'           => 'decimal:7',
        'es_para_otro_solicitud'  => 'boolean',
        'fecha_hora_solicitud'    => 'datetime',
        'tiempo_estimado_solicitud' => 'integer',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function usuario(): BelongsTo
    {
        return $this->belongsTo(Usuario::class, 'usuario_id');
    }

    public function ambulancia(): BelongsTo
    {
        return $this->belongsTo(Ambulancia::class, 'ambulancia_id');
    }

    public function tipoEmergencia(): BelongsTo
    {
        return $this->belongsTo(TipoEmergencia::class, 'tipo_emergencia_id');
    }

    public function seguimientos(): HasMany
    {
        return $this->hasMany(Seguimiento::class, 'solicitud_id');
    }

    public function historialEstados(): HasMany
    {
        return $this->hasMany(HistorialEstado::class, 'solicitud_id');
    }
}
