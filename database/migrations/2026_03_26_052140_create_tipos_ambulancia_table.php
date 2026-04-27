<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('tipos_ambulancia', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Clasificación ───────────────────────────────
            $table->string('nombre_tipo_ambulancia', 50);
            $table->char('sigla_tipo_ambulancia', 5);
            $table->text('descripcion_tipo_ambulancia')->nullable();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('tipos_ambulancia');
    }
};