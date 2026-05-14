<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CodigoOtp extends Model
{
    protected $table = 'codigos_otp';

    protected $fillable = [
        'email',
        'codigo',
        'usado',
        'expira_en',
    ];

    protected $casts = [
        'usado'     => 'boolean',
        'expira_en' => 'datetime',
    ];

    public function estaVigente(): bool
    {
        return !$this->usado && $this->expira_en->isFuture();
    }
}
