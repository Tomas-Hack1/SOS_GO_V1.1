<?php

 use Illuminate\Database\Migrations\Migration;
 use Illuminate\Database\Schema\Blueprint;
 use Illuminate\Support\Facades\Schema;

 return new class extends Migration {

     public function up(): void {
         Schema::create('usuarios', function (Blueprint $table) {

             // ── Clave primaria ──────────────────────────────
             $table->id(); // id UNSIGNED BIGINT AUTO_INCREMENT PK

             // ── Identidad ───────────────────────────────────
             $table->string('nombre_usuario', 80);
             $table->string('apellidos_usuario', 100);
             $table->string('username_usuario', 50)->unique();
             $table->string('email_usuario', 100)->unique();
             $table->string('password_usuario', 255);

             // ── Documento ───────────────────────────────────
             $table->enum('tipo_doc_usuario', ['CC', 'TI', 'CE', 'PA']);
             $table->string('num_doc_usuario', 20)->unique();

             // ── Datos personales ────────────────────────────
             $table->string('telefono_usuario', 15);
             $table->enum('tipo_sangre_usuario', ['A+','A-','B+','B-','AB+','AB-','O+','O-'])->nullable();
             $table->string('foto_url_usuario', 255)->nullable();

             // ── Control de acceso ───────────────────────────
             $table->enum('rol_usuario', ['usuario', 'paramedico'])->default('usuario');

             // ── Timestamps automáticos ──────────────────────
             $table->timestamps(); // created_at + updated_at
         });
     }

     public function down(): void {
         Schema::dropIfExists('usuarios');
     }
 };