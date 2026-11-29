<?php

declare(strict_types=1);

namespace App\Domain\Customer\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Comment\Concerns\HasComments;
use App\Domain\Comment\Contracts\Commentable;
use App\Domain\Comment\Models\Comment;
use App\Domain\Customer\Actions\AllocateCustomerIdentifier;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use App\Domain\Identity\Models\User;
use Database\Factories\CustomerFactory;
use Illuminate\Auth\Authenticatable as AuthenticatableTrait;
use Illuminate\Contracts\Auth\Authenticatable;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Laravel\Sanctum\HasApiTokens;

/**
 * A customer of the printing business — and, when they install the app, an account that signs in.
 *
 * `code` is deliberately absent from the fillable list: it is allocated by
 * {@see AllocateCustomerIdentifier} and must never be
 * settable from a request.
 *
 * Soft deleting does not change the standing rule that a customer is *deactivated*, never
 * deleted — there is still no destroy route. It is the floor under that rule: if one is ever
 * removed, by a console command or a future endpoint, the row and its history survive. It is
 * also what makes a removed customer stop authenticating the same instant: the global scope
 * applies to the provider's token lookup, so no line of auth code has to check for it.
 *
 * **Authenticatable, but deliberately not Authorizable.** The obvious move is to extend
 * `Illuminate\Foundation\Auth\User` the way {@see User} does. That
 * class carries the `Authorizable` trait, which would give this model a `can()` — and
 * `AppServiceProvider::boot()` registers `Gate::before(fn (User $user) => ...)`, type-hinted on
 * the employee model. A `Customer` reaching that closure is a `TypeError`, i.e. a 500 from
 * whatever resource happened to ask. Taking the bare `Authenticatable` contract instead means a
 * customer has no `can()` at all, so the mistake is a missing method at the call site rather than
 * a crash in production — and the rule it enforces is the real one: **a customer is never
 * authorised, only identified.** Client resources must never ask the gate anything.
 *
 * `HasApiTokens` issues ordinary personal access tokens from the same table the staff app uses.
 * What keeps the two apart is the `customer` guard's provider in config/auth.php, not the token.
 */
#[UseFactory(CustomerFactory::class)]
#[Fillable(['name', 'phone', 'city_id', 'region_id', 'is_active'])]
#[Hidden(['password'])]
class Customer extends Model implements Authenticatable, Commentable, HasAuditTrail
{
    /** @use HasFactory<CustomerFactory> */
    use Auditable, AuthenticatableTrait, HasApiTokens, HasComments, HasFactory, SoftDeletes;

    /**
     * Remember tokens belong to session authentication, and this account only ever arrives
     * holding a Sanctum token.
     *
     * Overridden as a method rather than by redeclaring the trait's `$rememberTokenName`
     * property — PHP refuses that composition outright, because the trait already defines it.
     * An empty name is what `Authenticatable::getRememberToken()` checks for, so the whole
     * mechanism switches off and nothing reaches for a `remember_token` column the migration
     * deliberately did not add.
     */
    public function getRememberTokenName(): string
    {
        return '';
    }

    /**
     * Everything {@see CustomerShopResource} renders about a shop — and the customer's own
     * default address beside them, because every screen that shows the shops is one the order
     * form's starting place is read from.
     *
     * Named once because five call sites load it — create, update, show, activation and the
     * list — and a relation added to the resource but forgotten at one of them is not a broken
     * response, it is a silent query per row that nobody notices until the list is slow.
     *
     * وروابط التواصل معها للسبب نفسه: كلّ شاشةٍ ترسم العميل من هذه الاستجابة ترسم روابطه.
     *
     * @var list<string>
     */
    public const SHOP_RELATIONS = ['shops.businessField', 'shops.city', 'shops.region', 'city', 'region', 'socialLinks'];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            // Hashed on the way in, so no caller can store a plaintext password by forgetting to
            // hash it — the same guard `User` relies on. `password` is absent from the fillable
            // list as well: it is set by the two actions that own it and by nothing else.
            'password' => 'hashed',
            // Not a column: {@see \App\Domain\Customer\Queries\CustomerListQuery} selects it as
            // a subquery when the list is sorted by it, and a cast is what turns the string the
            // driver hands back into the date the resource formats. Absent on every other path,
            // which is why the resource asks `whenHas` before reading it.
            'last_order_at' => 'datetime',
            // «لا يرغب بالتواصل» — CUSTOMER-FOLLOWUP-PLAN.md D5. Never fillable: stamped with who
            // and when by SetMarketingOptOut, so a customer edit cannot clear it in passing.
            'marketing_opt_out_at' => 'datetime',
        ];
    }

    /** Whether the customer asked for no marketing contact — no follow-up task is made for them. */
    public function hasOptedOutOfMarketing(): bool
    {
        return $this->marketing_opt_out_at !== null;
    }

    /**
     * Who recorded «لا يرغب بالتواصل».
     *
     * @return BelongsTo<User, $this>
     */
    public function marketingOptOutBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'marketing_opt_out_by');
    }

    /**
     * @return HasMany<CustomerShop, $this>
     */
    /**
     * The artwork this customer wants printed — an image or a PDF each.
     *
     * Newest first: the design somebody is looking for is nearly always the one just uploaded.
     *
     * @return HasMany<CustomerDesign, $this>
     */
    public function designs(): HasMany
    {
        return $this->hasMany(CustomerDesign::class)->latest('id');
    }

    public function shops(): HasMany
    {
        return $this->hasMany(CustomerShop::class);
    }

    /**
     * روابط التواصل — صفحاته على فيسبوك وإنستغرام وغيرها.
     *
     * بترتيب إضافتها: هو الترتيب الذي كتبها به من سجّلها، وتُرسم به في الشاشتين.
     *
     * @return HasMany<CustomerSocialLink, $this>
     */
    public function socialLinks(): HasMany
    {
        return $this->hasMany(CustomerSocialLink::class)->orderBy('id');
    }

    /**
     * عنوان العميل: the city an order goes to when no shop is chosen and nobody says otherwise.
     *
     * A default the order form starts from, never a fact about an order — orders copy the name
     * when they are taken. Resolves to null for a customer with no address, and for one left
     * pointing at a city that has since been soft-deleted.
     *
     * @return BelongsTo<City, $this>
     */
    public function city(): BelongsTo
    {
        return $this->belongsTo(City::class);
    }

    /**
     * The neighbourhood of that default address, when it is known.
     *
     * @return BelongsTo<Region, $this>
     */
    public function region(): BelongsTo
    {
        return $this->belongsTo(Region::class);
    }

    /**
     * A customer's history includes their shops', because a shop is not a record anyone opens
     * on its own — it is edited through the customer, and "we moved their شارع الجمهورية branch"
     * is part of that customer's story.
     *
     * `withTrashed`, deliberately: a shop that was removed is precisely the change someone
     * reading the history is looking for.
     *
     * @return array<string, list<int|string>>
     */
    public function auditTrailSubjects(): array
    {
        return [
            $this->getMorphClass() => [$this->getKey()],
            (new CustomerShop)->getMorphClass() => $this->shops()->withTrashed()->pluck('id')->all(),
            // `withTrashed` deliberately: "who removed the logo we were printing?" is exactly
            // the question this history exists to answer, and a removed design is the only kind
            // anyone asks about.
            (new CustomerDesign)->getMorphClass() => $this->designs()->withTrashed()->pluck('id')->all(),
            // «من حذف صفحة الإنستغرام؟» سؤالٌ عن العميل نفسه، والمحذوف منها هو ما يُبحث عنه.
            (new CustomerSocialLink)->getMorphClass() => $this->socialLinks()->withTrashed()->pluck('id')->all(),
            // Same reasoning, and the same `withTrashed`: «من حذف الملاحظة؟» is a question about
            // this customer, and a removed note is the only kind anyone goes looking for.
            (new Comment)->getMorphClass() => $this->comments()->withTrashed()->pluck('id')->all(),
        ];
    }
}
