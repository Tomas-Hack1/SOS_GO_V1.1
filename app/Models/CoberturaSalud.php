<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CoberturaSalud extends Model
{
    protected $table = 'cobertura_salud';

    protected $fillable = [
        'usuario_id',
        'eps_cobertura',
        'arl_cobertura',
        'regimen_cobertura',
        'soat_vigente_cobertura',
        'donante_organos_cobertura',
        'fecha_inicio_cobertura',
        'fecha_fin_cobertura',
    ];

    protected $casts = [
        'soat_vigente_cobertura'    => 'boolean',
        'donante_organos_cobertura' => 'boolean',
        'fecha_inicio_cobertura'    => 'date',
        'fecha_fin_cobertura'       => 'date',
        'regimen_cobertura'         => 'string',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function usuario(): BelongsTo
    {
        return $this->belongsTo(Usuario::class, 'usuario_id');
    }
}
