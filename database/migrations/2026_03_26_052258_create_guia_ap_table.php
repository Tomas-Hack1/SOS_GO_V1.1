<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('guia_ap', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relación con tipo de emergencia ─────────────
            $table->foreignId('tipo_emergencia_id')
                  ->constrained('tipos_emergencia')
                  ->onDelete('cascade');

            // ── Contenido del paso ──────────────────────────
            $table->tinyInteger('paso_guia')->unsigned();
            $table->text('instruccion_guia');
            $table->string('imagen_url_guia', 255)->nullable();
            $table->string('video_url_guia', 255)->nullable();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('guia_ap');
    }
};