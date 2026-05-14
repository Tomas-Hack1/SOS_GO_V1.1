<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class GuiaAp extends Model
{
    protected $table = 'guia_ap';

    protected $fillable = [
        'tipo_emergencia_id',
        'paso_guia',
        'instruccion_guia',
        'imagen_url_guia',
        'video_url_guia',
    ];

    protected $casts = [
        'paso_guia' => 'integer',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function tipoEmergencia(): BelongsTo
    {
        return $this->belongsTo(TipoEmergencia::class, 'tipo_emergencia_id');
    }
}
