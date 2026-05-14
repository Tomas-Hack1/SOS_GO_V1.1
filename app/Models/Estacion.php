<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Estacion extends Model
{
    protected $table = 'estaciones';

    protected $fillable = [
        'nombre_estacion',
        'direccion_estacion',
        'ciudad_estacion',
        'lat_estacion',
        'lng_estacion',
    ];

    protected $casts = [
        'lat_estacion' => 'decimal:7',
        'lng_estacion' => 'decimal:7',
    ];

    // ── Relaciones ──────────────────────────────────────────────────────────

    public function ambulancias(): HasMany
    {
        return $this->hasMany(Ambulancia::class, 'estacion_id');
    }
}
