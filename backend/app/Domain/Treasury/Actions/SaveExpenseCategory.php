<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Actions;

use App\Domain\Treasury\Exceptions\AccountChangeRefused;
use App\Domain\Treasury\Models\ExpenseCategory;

/**
 * Adds or edits an expense category.
 *
 * The categories code relies on (`carrier_fee`, `advance`) may be renamed but not switched off,
 * and «سلفة موظف» keeps demanding its employee — settlement and the advance form both depend on
 * finding them as they are.
 */
final class SaveExpenseCategory
{
    /**
     * @param  array{name?: string, requires_employee?: bool, is_active?: bool, sort_order?: int, counts_in_profit?: bool}  $values
     */
    public function __invoke(?ExpenseCategory $category, array $values): ExpenseCategory
    {
        $category ??= new ExpenseCategory(['is_active' => true, 'requires_employee' => false]);

        // Courier fees are already in gross profit and an advance is a loan: counting either
        // again in net profit would subtract it twice, or subtract money that comes back.
        if ($category->isNeverInProfit()
            && array_key_exists('counts_in_profit', $values) && (bool) $values['counts_in_profit']) {
            $why = $category->code === ExpenseCategory::CARRIER_FEE
                ? 'أجرة التوصيل مخصومة من الربح الإجمالي أصلاً'
                : 'السلفة دينٌ على الموظف يُسترد';

            throw new AccountChangeRefused("«{$category->name}» لا يُخصم من صافي الربح — {$why}", 'counts_in_profit');
        }

        if ($category->isSystem()) {
            // بالقيمة لا بالهوية: `0` و`"0"` إطفاءٌ كما `false`، وقد يصل أيٌّ منها من غير الطلب.
            if (array_key_exists('is_active', $values) && ! (bool) $values['is_active']) {
                throw new AccountChangeRefused("تصنيف «{$category->name}» يعتمد عليه النظام ولا يُعطَّل", 'is_active');
            }

            unset($values['requires_employee']);
        }

        $category->fill($values)->save();

        return $category->refresh();
    }
}
