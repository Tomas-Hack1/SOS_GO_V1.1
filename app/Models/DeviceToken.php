<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphTo;

class DeviceToken extends Model
{
    protected $table = 'device_tokens';

    protected $fillable = [
        'tokenable_type',
        'tokenable_id',
        'token',
        'plataforma',
        'activo',
    ];

    protected $casts = [
        'activo' => 'boolean',
    ];

    public function tokenable(): MorphTo
    {
        return $this->morphTo();
    }
}
