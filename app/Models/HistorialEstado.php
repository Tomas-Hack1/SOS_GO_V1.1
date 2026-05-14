<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HistorialEstado extends Model
{
    protected $table = 'historial_estados';

    protected $fillable = [
        'solicitud_id',
        'estado_historial',
        'timestamp_historial',
    ];

    protected $casts = [
        'timestamp_historial' => 'datetime',
        'estado_historial'    => 'string',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function solicitud(): BelongsTo
    {
        return $this->belongsTo(Solicitud::class, 'solicitud_id');
    }
}
