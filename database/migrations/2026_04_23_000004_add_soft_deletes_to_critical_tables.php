<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('usuarios', fn(Blueprint $t) => $t->softDeletes());
        Schema::table('paramedicos', fn(Blueprint $t) => $t->softDeletes());
        Schema::table('solicitudes', fn(Blueprint $t) => $t->softDeletes());
        Schema::table('ambulancias', fn(Blueprint $t) => $t->softDeletes());
    }

    public function down(): void
    {
        Schema::table('usuarios', fn(Blueprint $t) => $t->dropSoftDeletes());
        Schema::table('paramedicos', fn(Blueprint $t) => $t->dropSoftDeletes());
        Schema::table('solicitudes', fn(Blueprint $t) => $t->dropSoftDeletes());
        Schema::table('ambulancias', fn(Blueprint $t) => $t->dropSoftDeletes());
    }
};
