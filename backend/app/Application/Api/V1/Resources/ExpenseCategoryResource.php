<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Treasury\Models\ExpenseCategory;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin ExpenseCategory
 */
class ExpenseCategoryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'code' => $this->code,
            // `expense`, or `income` for the categories «تسجيل دين لنا» names — TREASURY-DESIGN §٢٦.
            'kind' => $this->kind ?? ExpenseCategory::KIND_EXPENSE,
            'is_system' => $this->isSystem(),
            'requires_employee' => (bool) $this->requires_employee,
            'is_active' => (bool) $this->is_active,
            'sort_order' => (int) $this->sort_order,
            // Comes off net profit on the profit report. `can_count_in_profit` is false on the
            // two categories where the switch must stay off.
            'counts_in_profit' => (bool) ($this->counts_in_profit ?? true),
            'can_count_in_profit' => ! $this->isNeverInProfit(),
        ];
    }
}
