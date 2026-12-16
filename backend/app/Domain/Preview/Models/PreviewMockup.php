<?php

declare(strict_types=1);

namespace App\Domain\Preview\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Identity\Models\User;
use Database\Factories\PreviewMockupFactory;
use Illuminate\Contracts\Filesystem\Filesystem;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Facades\Storage;

/**
 * A product the design preview tool can show a customer's artwork on: a photo, the product's
 * real size, its margins, and where its face sits in the photo.
 *
 * A standalone record rather than a field on a catalog product: the photo is a flat, front-facing
 * mockup chosen for the preview, and nothing else points at it, so it is deletable (soft) like a
 * billboard.
 *
 * The media columns are the `billboards` layer: disk and path per row, no URL stored, public disk.
 * `face_*` are fractions of the image, so they do not depend on how big it is drawn.
 */
#[UseFactory(PreviewMockupFactory::class)]
#[Fillable([
    'name', 'disk', 'path', 'original_filename', 'mime_type', 'size_bytes',
    'width_px', 'height_px',
    'width_cm', 'height_cm',
    'margin_top_cm', 'margin_bottom_cm', 'margin_start_cm', 'margin_end_cm',
    'face_left', 'face_top', 'face_right', 'face_bottom',
    'sort_order', 'is_active',
])]
class PreviewMockup extends Model
{
    /** @use HasFactory<PreviewMockupFactory> */
    use Auditable, HasFactory, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            'sort_order' => 'integer',
            'size_bytes' => 'integer',
            'width_px' => 'integer',
            'height_px' => 'integer',
            'width_cm' => 'float',
            'height_cm' => 'float',
            'margin_top_cm' => 'float',
            'margin_bottom_cm' => 'float',
            'margin_start_cm' => 'float',
            'margin_end_cm' => 'float',
            'face_left' => 'float',
            'face_top' => 'float',
            'face_right' => 'float',
            'face_bottom' => 'float',
        ];
    }

    /**
     * What staff and customers are offered: switched-on rows only. The management list does not
     * use it — an item you cannot see is one you cannot switch back on.
     *
     * @param  Builder<PreviewMockup>  $query
     */
    public function scopeActive(Builder $query): void
    {
        $query->where('is_active', true);
    }

    /**
     * The order staff arranged. `id` breaks ties so equal positions never shuffle between calls.
     *
     * @param  Builder<PreviewMockup>  $query
     */
    public function scopeOrdered(Builder $query): void
    {
        $query->orderBy('sort_order')->orderBy('id');
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function createdBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function storage(): Filesystem
    {
        return Storage::disk($this->disk);
    }

    /** Built on demand from the disk the file lives on, never stored. */
    public function imageUrl(): string
    {
        return $this->storage()->url($this->path);
    }
}
