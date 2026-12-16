<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The products the design preview tool draws a customer's artwork on.
 *
 * **Media columns are the `billboards` layer exactly** — disk and path per row, no URL stored —
 * on the public disk. Soft deleted like billboards: nothing points at a mockup, but the audit
 * trail still names who removed it.
 *
 * `face_*` are fractions of the image (0–1) marking the product's whole face; the margins are
 * `start`/`end` rather than left/right because the apps are RTL. The printable area is derived:
 * size minus margins.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('preview_mockups', function (Blueprint $table) {
            $table->id();

            $table->string('name', 120);

            $table->string('disk', 32);
            $table->string('path');
            $table->string('original_filename')->nullable();
            $table->string('mime_type', 64)->nullable();
            $table->unsignedBigInteger('size_bytes')->nullable();
            $table->unsignedInteger('width_px')->nullable();
            $table->unsignedInteger('height_px')->nullable();

            $table->decimal('width_cm', 6, 1);
            $table->decimal('height_cm', 6, 1);
            $table->decimal('margin_top_cm', 5, 1);
            $table->decimal('margin_bottom_cm', 5, 1);
            $table->decimal('margin_start_cm', 5, 1);
            $table->decimal('margin_end_cm', 5, 1);

            $table->decimal('face_left', 5, 4);
            $table->decimal('face_top', 5, 4);
            $table->decimal('face_right', 5, 4);
            $table->decimal('face_bottom', 5, 4);

            $table->unsignedInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);

            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();

            $table->timestamps();
            $table->softDeletes()->index();

            // What both list endpoints order and filter by.
            $table->index(['is_active', 'sort_order']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('preview_mockups');
    }
};
