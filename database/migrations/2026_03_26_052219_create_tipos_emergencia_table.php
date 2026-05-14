<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('tipos_emergencia', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Clasificación ───────────────────────────────
            $table->string('nombre_tipo_emergencia', 100);
            $table->text('descripcion_tipo_emergencia')->nullable();
            $table->tinyInteger('prioridad_tipo_emergencia')
                  ->unsigned()
                  ->default(3);
            $table->string('icono_url_tipo_emergencia', 255)->nullable();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('tipos_emergencia');
    }
};