<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Seguimiento extends Model
{
    protected $table = 'seguimiento';

    protected $fillable = [
        'solicitud_id',
        'estado_paciente_seguimiento',
        'notas_seguimiento',
        'timestamp_seguimiento',
    ];

    protected $casts = [
        'timestamp_seguimiento'      => 'datetime',
        'estado_paciente_seguimiento' => 'string',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function solicitud(): BelongsTo
    {
        return $this->belongsTo(Solicitud::class, 'solicitud_id');
    }
}
