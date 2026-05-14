<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Turno extends Model
{
    protected $table = 'turnos';

    protected $fillable = [
        'paramedico_id',
        'ambulancia_id',
        'hora_inicio_turno',
        'hora_fin_turno',
        'estado_turno',
    ];

    protected $casts = [
        'hora_inicio_turno' => 'datetime',
        'hora_fin_turno'    => 'datetime',
        'estado_turno'      => 'string',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function paramedico(): BelongsTo
    {
        return $this->belongsTo(Paramedico::class, 'paramedico_id');
    }

    public function ambulancia(): BelongsTo
    {
        return $this->belongsTo(Ambulancia::class, 'ambulancia_id');
    }
}
