<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('estaciones', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Datos de la estación ────────────────────────
            $table->string('nombre_estacion', 100);
            $table->string('direccion_estacion', 200);
            $table->string('ciudad_estacion', 80);

            // ── Coordenadas GPS ─────────────────────────────
            $table->decimal('lat_estacion', 10, 7);
            $table->decimal('lng_estacion', 10, 7);

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('estaciones');
    }
};