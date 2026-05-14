<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HistorialMedicoDetalle extends Model
{
    protected $table = 'historial_medico_detalle';

    protected $fillable = [
        'usuario_id',
        'tipo_historial',
        'descripcion_historial',
        'fecha_inicio_historial',
        'activo_historial',
    ];

    protected $casts = [
        'fecha_inicio_historial' => 'date',
        'activo_historial'       => 'boolean',
        'tipo_historial'         => 'string',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function usuario(): BelongsTo
    {
        return $this->belongsTo(Usuario::class, 'usuario_id');
    }
}
