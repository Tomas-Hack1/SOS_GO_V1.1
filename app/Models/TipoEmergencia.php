<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class TipoEmergencia extends Model
{
    protected $table = 'tipos_emergencia';

    protected $fillable = [
        'nombre_tipo_emergencia',
        'descripcion_tipo_emergencia',
        'prioridad_tipo_emergencia',
        'icono_url_tipo_emergencia',
    ];

    protected $casts = [
        'prioridad_tipo_emergencia' => 'integer',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function solicitudes(): HasMany
    {
        return $this->hasMany(Solicitud::class, 'tipo_emergencia_id');
    }

    public function guiasAp(): HasMany
    {
        return $this->hasMany(GuiaAp::class, 'tipo_emergencia_id');
    }
}
