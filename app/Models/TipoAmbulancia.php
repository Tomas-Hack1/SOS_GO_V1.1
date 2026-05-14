<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class TipoAmbulancia extends Model
{
    protected $table = 'tipos_ambulancia';

    protected $fillable = [
        'nombre_tipo_ambulancia',
        'sigla_tipo_ambulancia',
        'descripcion_tipo_ambulancia',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function ambulancias(): HasMany
    {
        return $this->hasMany(Ambulancia::class, 'tipo_id');
    }
}
