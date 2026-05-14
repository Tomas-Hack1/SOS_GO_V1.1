<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class UbicacionAmbulancia extends Model
{
    public $timestamps = false;

    protected $table = 'ubicaciones_ambulancia';

    protected $fillable = [
        'ambulancia_id',
        'lat',
        'lng',
        'velocidad_kmh',
        'registrado_en',
    ];

    protected $casts = [
        'lat'           => 'decimal:7',
        'lng'           => 'decimal:7',
        'registrado_en' => 'datetime',
    ];

    public function ambulancia(): BelongsTo
    {
        return $this->belongsTo(Ambulancia::class, 'ambulancia_id');
    }
}
