<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Enums\Currency;
use Database\Factories\TreasuryAccountFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * A place money is: الكاش الرئيسي, المصرف, مصرف علي, ليبيانا, النورس.
 *
 * **No balance column.** The balance is the sum of {@see TreasuryMovement} rows — ask
 * `AccountBalances` for it. `kind`, `system_code` and `created_by` are stamped by the Action and
 * never fillable: a payload that could set `system_code` could redirect the Nawris webhook.
 *
 * @property Currency $currency every amount on the account is in it — USD-ACCOUNTS §٣. Stamped
 *                              by the Action, never fillable
 * @property ?int $pickup_city_id the «استلام مكتب» branch whose cash lands here — §١٩
 * @property ?int $vendor_id the vendor a payable is the debt to — §٢٠. Never fillable: only the
 *                           purchase-order context opens one, through `TreasuryService`
 */
#[UseFactory(TreasuryAccountFactory::class)]
#[Fillable(['name', 'holder_user_id', 'is_default', 'is_active', 'is_collected', 'notes'])]
class TreasuryAccount extends Model implements HasAuditTrail
{
    /** @use HasFactory<TreasuryAccountFactory> */
    use Auditable, HasFactory, SoftDeletes;

    public const NAWRIS = 'nawris';

    /**
     * «مبالغ زائدة للزبائن» — the payable holding what customers paid beyond their orders, until
     * each excess is refunded or kept. Opened the first time one is taken; moved by the orders'
     * ledger alone, like a vendor's payable by its purchase orders.
     */
    public const CUSTOMER_EXCESS = 'customer_excess';

    /**
     * «أرصدة محافظ الزبائن» — the payable holding what the shop owes customers in their wallets.
     * Its balance is always minus the sum of every wallet; `wallets:check` proves it. Opened the
     * first time a wallet moves; moved by the wallet and the orders' ledger alone.
     * CUSTOMER-WALLET §٤.
     */
    public const CUSTOMER_WALLETS = 'customer_wallets';

    /**
     * «أرصدة محافظ الموظفين» — ما على الشركة لموظفيها في محافظهم. رصيده دائماً سالبُ مجموع المحافظ،
     * و`wallets:check` يثبت ذلك. يُفتح عند أول حركة، ولا تحرّكه إلا المحافظ. EMPLOYEE-WALLET-DESIGN §٤.
     */
    public const EMPLOYEE_WALLETS = 'employee_wallets';

    /**
     * «Ezone» — what EzonePay collected for the shop and has not paid out to the bank yet. Every
     * online top-up lands here, its fee leaves as an expense, and a payout carries the rest to the
     * bank. Seeded by migration. CUSTOMER-WALLET §٥.
     */
    public const EZONE = 'ezone';

    /**
     * A new account takes the last place of its kind (§٢٦), however it was opened — by hand, or by
     * the purchase-order and wallet contexts opening a payable.
     */
    protected static function booted(): void
    {
        static::creating(function (self $account): void {
            if ((int) $account->sort_order === 0 && $account->kind !== null) {
                $account->sort_order = (int) static::withTrashed()->where('kind', $account->kind->value)->max('sort_order') + 1;
            }
        });
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'kind' => AccountKind::class,
            'currency' => Currency::class,
            'is_default' => 'boolean',
            'is_active' => 'boolean',
            // «يُجمَع عند التسوية» — false keeps this account's order money where it landed.
            'is_collected' => 'boolean',
            'sort_order' => 'integer',
        ];
    }

    /**
     * @param  Builder<self>  $query
     */
    public function scopeActive(Builder $query): void
    {
        $query->where('is_active', true);
    }

    /**
     * Dinar accounts alone — what every picker for a customer's money, a refund, a settlement or
     * an investor offers. A dollar account is reached on purpose or not at all (USD-ACCOUNTS §٣).
     *
     * @param  Builder<self>  $query
     */
    public function scopeInDinars(Builder $query): void
    {
        $query->where('currency', Currency::Lyd->value);
    }

    /** Whether this account holds dollars — every amount on it is then dollars. */
    public function isDollar(): bool
    {
        return $this->currency === Currency::Usd;
    }

    /** Whether code depends on this account by its system code — the Nawris account. */
    public function isSystem(): bool
    {
        return $this->system_code !== null;
    }

    /**
     * A vendor's payable: purchase orders and vendor payments move it, and nothing by hand —
     * the vendor's own screens hold the reasons, and a hand transfer would leave them behind.
     */
    public function isVendorPayable(): bool
    {
        return $this->vendor_id !== null;
    }

    /**
     * «مبالغ زائدة للزبائن»: the orders' payments and refunds move it, and nothing by hand — the
     * same line a vendor's payable holds. A hand transfer would part it from what the orders say
     * their customers are owed.
     */
    public function isCustomerExcessPayable(): bool
    {
        return $this->system_code === self::CUSTOMER_EXCESS;
    }

    /**
     * «أرصدة محافظ الزبائن»: the same line as the excess payable — a hand transfer would part it
     * from what the wallets say their customers hold.
     */
    public function isCustomerWalletsPayable(): bool
    {
        return $this->system_code === self::CUSTOMER_WALLETS;
    }

    /**
     * «أرصدة محافظ الموظفين»: الخطُّ نفسه — تحويلٌ باليد يفصله عمّا تقوله المحافظ.
     */
    public function isEmployeeWalletsPayable(): bool
    {
        return $this->system_code === self::EMPLOYEE_WALLETS;
    }

    /**
     * «Ezone»: EzonePay fills it and «تحويل Ezone إلى المصرف» empties it — nothing is paid from it
     * by hand (the owner, 2026-10-11). Its opening and its count stay, like custody's.
     */
    public function isEzone(): bool
    {
        return $this->system_code === self::EZONE;
    }

    /**
     * A receivable kept by hand («ذمة مالية» for a party — بريمولا، قرض المالك): the one kind of
     * payable the four receivable operations and «تصحيح حركة مالية» reach — TREASURY-DESIGN §٢٦.
     * The vendor and system payables keep moving by their own screens alone.
     */
    public function isReceivable(): bool
    {
        return $this->kind === AccountKind::Payable && $this->vendor_id === null && $this->system_code === null;
    }

    /** Whether this person may read the account without `treasury.view` — it is in their name. */
    public function isHeldBy(?User $user): bool
    {
        return $user !== null && (int) $this->holder_user_id === (int) $user->getKey();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function holder(): BelongsTo
    {
        return $this->belongsTo(User::class, 'holder_user_id');
    }

    /**
     * Where this custody's money goes at «تم التسوية» when nobody picks. Custody only.
     *
     * @return BelongsTo<self, $this>
     */
    public function settlesInto(): BelongsTo
    {
        return $this->belongsTo(self::class, 'settles_into_account_id');
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    /**
     * @return HasMany<TreasuryMovement, $this>
     */
    public function movements(): HasMany
    {
        return $this->hasMany(TreasuryMovement::class, 'account_id');
    }
}
