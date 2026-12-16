<?php

declare(strict_types=1);

namespace App\Domain\Preview\DTOs;

/**
 * What a request says about a preview mockup.
 *
 * **Every field is nullable and null means «not supplied», not «clear it»**, so a `PATCH` is a
 * partial edit: switching an item off must not touch its size or face.
 */
final readonly class PreviewMockupData
{
    public function __construct(
        public ?string $name = null,
        public ?float $widthCm = null,
        public ?float $heightCm = null,
        public ?float $marginTopCm = null,
        public ?float $marginBottomCm = null,
        public ?float $marginStartCm = null,
        public ?float $marginEndCm = null,
        public ?float $faceLeft = null,
        public ?float $faceTop = null,
        public ?float $faceRight = null,
        public ?float $faceBottom = null,
        public ?int $sortOrder = null,
        public ?bool $isActive = null,
    ) {}

    /**
     * Built from already-validated request data — the one place an array crosses into this
     * context.
     *
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        $name = isset($validated['name']) ? trim((string) $validated['name']) : '';

        return new self(
            name: $name !== '' ? $name : null,
            widthCm: self::floatOrNull($validated, 'width_cm'),
            heightCm: self::floatOrNull($validated, 'height_cm'),
            marginTopCm: self::floatOrNull($validated, 'margin_top_cm'),
            marginBottomCm: self::floatOrNull($validated, 'margin_bottom_cm'),
            marginStartCm: self::floatOrNull($validated, 'margin_start_cm'),
            marginEndCm: self::floatOrNull($validated, 'margin_end_cm'),
            faceLeft: self::floatOrNull($validated, 'face_left'),
            faceTop: self::floatOrNull($validated, 'face_top'),
            faceRight: self::floatOrNull($validated, 'face_right'),
            faceBottom: self::floatOrNull($validated, 'face_bottom'),
            sortOrder: isset($validated['sort_order']) ? (int) $validated['sort_order'] : null,
            isActive: array_key_exists('is_active', $validated) && $validated['is_active'] !== null
                ? filter_var($validated['is_active'], FILTER_VALIDATE_BOOLEAN)
                : null,
        );
    }

    /**
     * Only the columns that were sent, keyed by column name.
     *
     * @return array<string, mixed>
     */
    public function toAttributes(): array
    {
        return array_filter([
            'name' => $this->name,
            'width_cm' => $this->widthCm,
            'height_cm' => $this->heightCm,
            'margin_top_cm' => $this->marginTopCm,
            'margin_bottom_cm' => $this->marginBottomCm,
            'margin_start_cm' => $this->marginStartCm,
            'margin_end_cm' => $this->marginEndCm,
            'face_left' => $this->faceLeft,
            'face_top' => $this->faceTop,
            'face_right' => $this->faceRight,
            'face_bottom' => $this->faceBottom,
            'sort_order' => $this->sortOrder,
            'is_active' => $this->isActive,
        ], fn (mixed $value): bool => $value !== null);
    }

    /**
     * @param  array<string, mixed>  $validated
     */
    private static function floatOrNull(array $validated, string $key): ?float
    {
        return isset($validated[$key]) && $validated[$key] !== '' ? (float) $validated[$key] : null;
    }
}
