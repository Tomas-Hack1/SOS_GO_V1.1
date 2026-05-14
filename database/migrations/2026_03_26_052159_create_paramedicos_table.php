<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('paramedicos', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Identidad ───────────────────────────────────
            $table->string('nombre_paramedico', 80);
            $table->string('apellidos_paramedico', 100);
            $table->string('username_paramedico', 50)->unique();
            $table->string('password_paramedico', 255);
            $table->string('num_licencia_paramedico', 20)->unique();

            // ── Contacto y perfil ───────────────────────────
            $table->string('telefono_paramedico', 15);
            $table->string('especialidad_paramedico', 100)->nullable();
            $table->string('foto_url_paramedico', 255)->nullable();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('paramedicos');
    }
};