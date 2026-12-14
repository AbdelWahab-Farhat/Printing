<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * An employee's profile photo.
 *
 * The disk and the path, never a URL — the same contract every stored file in this schema keeps
 * (see `HasStoredFile`). Both null means «no photo», and the app draws the first letter of the
 * name instead.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->string('photo_disk')->nullable();
            $table->string('photo_path')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->dropColumn(['photo_disk', 'photo_path']);
        });
    }
};
