<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Customer\Support\PrintColors;
use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Order\Enums\PaymentMethod;
use App\Domain\Order\Enums\TransitionFieldType;
use App\Domain\Order\Support\TransitionFields;
use App\Support\DecimalText;
use Illuminate\Validation\Rule;

/**
 * One thing a status change asks the person making it for.
 *
 * **The description and the validation are the same object.** {@see toArray()} is what the app
 * draws and {@see rules()} is what the request accepts, both read off these properties — so a
 * form cannot offer a field the endpoint would reject, and a field cannot quietly stop being
 * required on one side only.
 *
 * Built by {@see TransitionFields}, which knows *which* fields a
 * particular order owes for a particular move. This class knows nothing about orders.
 */
final class TransitionField
{
    private function __construct(
        public readonly string $key,
        public readonly TransitionFieldType $type,
        public readonly string $label,
        public readonly bool $required,
        public readonly bool $multiple = false,
        public readonly bool $multiline = false,
        public readonly ?string $hint = null,
        public readonly ?float $min = null,
        public readonly ?float $max = null,
        public readonly ?string $value = null,
        /**
         * What to write on the box when [$value] is an id rather than something a person reads.
         *
         * **Only the types whose list the app owns set it.** «شركة التوصيل» travels as
         * `shipping_companies.id`, so a form opening on the usual carrier would open on a
         * number nobody recognises — and making the app fetch the list to learn one name is a
         * request over a mobile connection to answer a question the server had already answered.
         * An answer nobody can read is an answer nobody agreed to.
         */
        public readonly ?string $valueLabel = null,
        /**
         * The choices, for the one type that carries its own — see
         * {@see TransitionFieldType::PaymentMethod}.
         *
         * @var list<array{value: string, label: string}>
         */
        public readonly array $options = [],
        /**
         * The field this one becomes required by: empty is fine on its own, and refused the
         * moment [$requiredWith] is answered.
         *
         * **A rule with no home anywhere else.** «طريقة الدفع» is meaningless without an amount
         * and mandatory with one — the ledger will not take an entry lacking it — and neither
         * `required` nor `nullable` can say that. Written here rather than in the FormRequest so
         * the app can hold the same rule off the same description.
         */
        public readonly ?string $requiredWith = null,
        /**
         * The field-and-answer that makes this one mandatory: `['key' => …, 'value' => …]`.
         *
         * **The sibling of [$requiredWith], for a rule that turns on a particular answer rather
         * than on any answer at all.** «الواصل» is optional beside a card and obligatory beside
         * a transfer, and which of the two is decided by a chip on the same screen — so neither
         * `required` nor the field's own properties can say it. Maps straight onto Laravel's
         * `required_if`, and travels to the app so the button greys on the same rule.
         *
         * @var array{key: string, value: string}|null
         */
        public readonly ?array $requiredIf = null,
        /**
         * What a [TransitionFieldType::File] will accept, read off `config/media.php`.
         *
         * @var list<string>
         */
        public readonly array $extensions = [],
        public readonly ?int $maxKilobytes = null,
        /**
         * When a {@see TransitionFieldType::Confirmation} is asked: `['key' => …, 'above' => …]` —
         * the answer to [key] went past [above]. Null on every other type.
         *
         * @var array{key: string, above: string}|null
         */
        public readonly ?array $confirmWhen = null,
        /**
         * The inks a {@see TransitionFieldType::PrintColors} reminder shows. Empty on every other
         * type, and then left out of {@see toArray()} altogether.
         *
         * @var list<array{name: string, code: string|null, hex: string|null}>
         */
        public readonly array $colors = [],
        /**
         * A {@see TransitionFieldType::Number} that takes whole dinars only — the عربون boxes.
         * `regex` rather than `integer`, which refuses the `25.00` an app sends back.
         */
        public readonly bool $whole = false,
        /**
         * The unit the figure is counted in ("kg", "piece"), for the app to print beside it.
         * Null on every field whose label already says it, which is every status-change field.
         */
        public readonly ?string $unit = null,
        /**
         * **Shown, never answered.** The box draws its [$value] read-only, the app sends nothing
         * for it, and {@see rules()} refuses it outright — so a lock the screen draws is a lock the
         * endpoint keeps, from one description. [$lockReason] says why when the lock is a refusal
         * ("after the press…"); null when the field is simply not something a person types, like a
         * figure that follows another one.
         */
        public readonly bool $locked = false,
        public readonly ?string $lockReason = null,
        /**
         * The key of the field whose answer this one shows while it changes. "Stock quantity" of a
         * line stocked in the unit it is sold in *is* the quantity, so it follows that box rather
         * than being typed twice. Only ever set on a locked field.
         */
        public readonly ?string $follows = null,
        /**
         * The key whose change empties this box: its answer belonged to the old value of that
         * one, so it has to be typed again. The weight drawn for 1,000 bags says nothing about
         * 500 — a screen that sent it back unchanged would leave the shelf as it was. The app
         * clears the box when that key moves; the endpoint refuses the old figure beside it.
         */
        public readonly ?string $resetWith = null,
    ) {}

    /**
     * «ألوان الطباعة» once more before the press — {@see TransitionFieldType::PrintColors}.
     *
     * @param  list<array{name: string, code: string|null, hex: string|null}>  $colors
     */
    public static function printColors(string $key, string $label, string $hint, array $colors): self
    {
        return new self(
            key: $key,
            type: TransitionFieldType::PrintColors,
            label: $label,
            required: false,
            hint: $hint,
            colors: $colors,
        );
    }

    /**
     * «ألوان الطباعة» asked on the move into the press — {@see TransitionFieldType::PrintColorsInput}.
     * [$colors] is what the sheet opens on: the version's own list, however incomplete.
     *
     * @param  list<array{name: string, code: string|null, hex: string|null}>  $colors
     */
    public static function printColorsInput(string $key, string $label, string $hint, array $colors, bool $required = true): self
    {
        return new self(
            key: $key,
            type: TransitionFieldType::PrintColorsInput,
            label: $label,
            required: $required,
            hint: $hint,
            colors: $colors,
        );
    }

    /**
     * A yes the app asks for at the moment of sending, and only when another answer crossed a
     * line — {@see TransitionFieldType::Confirmation}.
     *
     * [$label] is the question, «المبلغ يزيد على المتبقي — يُسجَّل الزائد إيراداً». Never required:
     * left out, the domain treats it as «لا» and refuses whatever it guards, which is also what an
     * app too old to know the type gets.
     */
    public static function confirmation(string $key, string $label, string $whenKey, string $above): self
    {
        return new self(
            key: $key,
            type: TransitionFieldType::Confirmation,
            label: $label,
            required: false,
            confirmWhen: ['key' => $whenKey, 'above' => $above],
        );
    }

    /**
     * A box the person ticks — {@see TransitionFieldType::Checkbox}. Required means it must be
     * ticked, not merely answered.
     */
    public static function checkbox(string $key, string $label, bool $required = false, ?string $hint = null): self
    {
        return new self(
            key: $key,
            type: TransitionFieldType::Checkbox,
            label: $label,
            required: $required,
            hint: $hint,
        );
    }

    /**
     * تحذيرٌ يُقرأ ولا يُجاب — {@see TransitionFieldType::Notice}.
     *
     * `required: false` دائماً و`key` له رغم أنه لا يُرسَل: القائمة تُرسم بمفاتيحها، ومفتاحٌ
     * فارغ يجعل عنصرَين في قائمةٍ واحدة متطابقَين أمام أيّ واجهة.
     */
    public static function notice(string $key, string $label, string $hint): self
    {
        return new self(
            key: $key,
            type: TransitionFieldType::Notice,
            label: $label,
            required: false,
            hint: $hint,
        );
    }

    /**
     * [$value] is what the box opens holding — the address already on the order, when a move
     * asks for it again.
     */
    public static function text(
        string $key,
        string $label,
        bool $required = false,
        bool $multiline = false,
        ?string $hint = null,
        ?string $value = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::Text,
            label: $label,
            required: $required,
            multiline: $multiline,
            hint: $hint,
            value: $value,
        );
    }

    /**
     * A delivery city and its region — {@see TransitionFieldType::Destination}. Always required:
     * the move it sits on means nothing without somewhere to deliver to.
     */
    public static function destination(string $key, string $label, ?string $hint = null): self
    {
        return new self(
            key: $key,
            type: TransitionFieldType::Destination,
            label: $label,
            required: true,
            hint: $hint,
        );
    }

    /**
     * A quantity, with the bounds this particular order puts on it.
     *
     * [$max] is a fact about the order rather than a rule — what was ordered of one size — so
     * it travels with the field and is enforced from the same place it is drawn.
     *
     * [$value] is what the box opens holding. **An answer, not a placeholder:** the field that
     * asks what arrived of a shortage opens filled with the whole of it, because that is what
     * leaving «نواقص» nearly always means, and a clerk who agrees taps once. Left null by every
     * field with no obvious answer — an empty box that suggests nothing is honest, one that
     * suggests a wrong number is not.
     *
     * **And it opens holding «1000», not «1000.000».** The scale belongs to the column the
     * figure was read out of; what the box holds is a number somebody is about to agree with or
     * correct. Trimmed here rather than at each caller so no field can be added that forgets —
     * see {@see DecimalText}.
     */
    public static function number(
        string $key,
        string $label,
        bool $required = false,
        ?float $min = 0,
        ?float $max = null,
        ?string $hint = null,
        ?string $value = null,
        bool $whole = false,
        ?string $unit = null,
        bool $locked = false,
        ?string $lockReason = null,
        ?string $follows = null,
        ?string $requiredWith = null,
        ?string $resetWith = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::Number,
            label: $label,
            required: $required,
            hint: $hint,
            min: $min,
            max: $max,
            // A whole box never opens on a fraction it would refuse: an عربون agreed before the
            // rule opens on its whole dinars.
            value: match (true) {
                $value === null => null,
                $whole => bcadd($value, '0', 0),
                default => DecimalText::trim($value),
            },
            requiredWith: $requiredWith,
            whole: $whole,
            unit: $unit,
            locked: $locked,
            lockReason: $lockReason,
            follows: $follows,
            resetWith: $resetWith,
        );
    }

    /**
     * How the money just taken was handed over.
     *
     * **The choices are passed in rather than read off `PaymentMethod`**, because the list is
     * narrower here than the business's: a method obliging a receipt cannot be offered on a
     * screen that uploads no files. {@see TransitionFields} decides which survive, and both the
     * picker and the rule below are built from what it decided — so the two cannot disagree.
     *
     * @param  list<PaymentMethod>  $methods
     */
    public static function paymentMethod(
        string $key,
        string $label,
        array $methods,
        ?string $requiredWith = null,
        ?string $hint = null,
        ?string $value = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::PaymentMethod,
            label: $label,
            required: false,
            hint: $hint,
            value: $value,
            options: array_values(array_map(
                fn (PaymentMethod $method) => [
                    'value' => $method->value,
                    'label' => $method->label(),
                ],
                $methods,
            )),
            requiredWith: $requiredWith,
        );
    }

    /**
     * A document or a photograph the move carries.
     *
     * [$extensions] and [$maxKilobytes] are the endpoint's own limits handed to the app, so the
     * two cannot disagree and the app keeps no copy of `config/media.php`. Never [$required] on
     * its own so far — what obliges a receipt is the *method* chosen beside it, which is what
     * [$requiredIf] says.
     *
     * @param  list<string>  $extensions
     * @param  array{key: string, value: string}|null  $requiredIf
     */
    public static function file(
        string $key,
        string $label,
        array $extensions,
        int $maxKilobytes,
        bool $required = false,
        ?array $requiredIf = null,
        ?string $hint = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::File,
            label: $label,
            required: $required,
            hint: $hint,
            requiredIf: $requiredIf,
            extensions: $extensions,
            maxKilobytes: $maxKilobytes,
        );
    }

    public static function customerDesigns(
        string $key,
        string $label,
        bool $required = false,
        ?string $hint = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::CustomerDesigns,
            label: $label,
            required: $required,
            multiple: true,
            hint: $hint,
        );
    }

    /**
     * One of the carriers the business deals with.
     *
     * No options travel with it — see {@see TransitionFieldType::ShippingCompany} — but the one
     * the business named as usual does, in [$value] and [$valueLabel]: the id to send back and
     * the name to write on the button. An answer, not a placeholder, and changeable with the
     * same tap that would have chosen it in the first place.
     */
    public static function shippingCompany(
        string $key,
        string $label,
        bool $required = false,
        ?string $hint = null,
        ?string $value = null,
        ?string $valueLabel = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::ShippingCompany,
            label: $label,
            required: $required,
            hint: $hint,
            value: $value,
            valueLabel: $valueLabel,
        );
    }

    /**
     * The outside workshop making this order.
     *
     * No options travel with it — see {@see TransitionFieldType::Vendor} — and no default
     * either, unlike the carrier: there is no «الوسيط المعتاد», because which vendor makes a job
     * depends on the job. An empty box that suggests nothing is honest; one that suggests the
     * last vendor used would be a guess somebody taps past.
     */
    public static function vendor(
        string $key,
        string $label,
        bool $required = false,
        ?string $hint = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::Vendor,
            label: $label,
            required: $required,
            hint: $hint,
        );
    }

    /**
     * A warehouse, chosen from the ones the business maintains.
     *
     * No options travel with it — see {@see TransitionFieldType::Warehouse}.
     */
    public static function warehouse(
        string $key,
        string $label,
        bool $required = false,
        ?string $hint = null,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::Warehouse,
            label: $label,
            required: $required,
            hint: $hint,
        );
    }

    /**
     * Which account the money goes into — empty lets the treasury decide.
     *
     * **Required only where there is nothing to decide by:** the settler holds several accounts of
     * a kind and «التسوية إلى حساب المسوّي» needs one of them (§٢٢). Then the answer must be one of
     * [$accounts] — their own — and the app draws no «تلقائي».
     *
     * @param  list<array{value: string, label: string, kind: string, methods: list<string>, is_default: bool}>  $accounts
     */
    public static function treasuryAccount(
        string $key,
        string $label,
        array $accounts,
        ?string $hint = null,
        ?string $value = null,
        ?string $valueLabel = null,
        bool $required = false,
    ): self {
        return new self(
            key: $key,
            type: TransitionFieldType::TreasuryAccount,
            label: $label,
            required: $required,
            hint: $hint,
            value: $value,
            valueLabel: $valueLabel,
            options: $accounts,
        );
    }

    /**
     * What the app renders.
     *
     * Every key is always present, `null` included: a client that has to distinguish "absent"
     * from "false" is a client written against one server's mood.
     *
     * @return array<string, mixed>
     */
    public function toArray(): array
    {
        return [
            'key' => $this->key,
            'type' => $this->type->value,
            'label' => $this->label,
            'required' => $this->required,
            'multiple' => $this->multiple,
            'multiline' => $this->multiline,
            'hint' => $this->hint,
            'min' => $this->min,
            'max' => $this->max,
            // Whole dinars only. An app too old to know the key keeps its decimal keyboard, and
            // the rule below still refuses a fraction with a sentence it can show.
            'whole' => $this->whole,
            // What the box opens holding, and null for almost every field. An app too old to
            // know the key simply opens empty, which is what it did before the key existed.
            'value' => $this->value,
            // What to write on the box when the value above is an id. Null for every field
            // whose value is already the thing a person reads.
            'value_label' => $this->valueLabel,
            // Empty for every type that fetches its own list. An app that reads it blindly draws
            // no picker for those, which is exactly what it drew before the key existed.
            'options' => $this->options,
            // The key that makes this one mandatory, or null. Sent so the app can grey its own
            // button on the same rule the endpoint enforces, rather than keeping a second copy.
            'required_with' => $this->requiredWith,
            // The same, for a rule that turns on a particular answer: `{key, value}` or null.
            'required_if' => $this->requiredIf,
            // What a file field will accept. Empty and null for every other kind.
            'extensions' => $this->extensions,
            'max_kilobytes' => $this->maxKilobytes,
            // When a confirmation is asked — `{key, above}` — and null on everything else.
            'confirm_when' => $this->confirmWhen,
            // The unit beside a figure, and whether the box is shown read-only and why. Null and
            // false on every status-change field; set by the line management screen. See
            // ManageLineFields.
            'unit' => $this->unit,
            'locked' => $this->locked,
            'lock_reason' => $this->lockReason,
            // The key whose answer this read-only box shows as it changes, or null.
            'follows' => $this->follows,
            // The key whose change empties this box, so it is typed again — or null.
            'reset_with' => $this->resetWith,
            // On the print-colors reminder alone, so no other field in the bag grows a key.
            ...(in_array($this->type, [TransitionFieldType::PrintColors, TransitionFieldType::PrintColorsInput], true)
                ? ['colors' => $this->colors]
                : []),
        ];
    }

    /**
     * What the request accepts, keyed for the `fields` bag.
     *
     * Ownership is deliberately *not* checked here: a design belonging to another customer is
     * refused by the domain when it is attached, in the same transaction as the move, so there
     * is one answer to that question rather than two that can disagree.
     *
     * [$bag] is where the answers hang in the request: `fields` for a status change, and none at
     * all for a form whose keys already say where they live (`lines.12.quantity`).
     *
     * @return array<string, array<int, mixed>>
     */
    public function rules(?string $bag = 'fields'): array
    {
        $path = fn (string $key): string => $bag === null ? $key : "{$bag}.{$key}";

        // A locked box is drawn read-only and never sent, so anything arriving under its key is
        // a client that ignored the description — refused under that key, with the reason.
        if ($this->locked) {
            return [$path($this->key) => ['prohibited']];
        }

        $presence = $this->required ? 'required' : 'nullable';

        // Not merged into [$presence]: `nullable` says "an empty answer passes the rules below",
        // and `required_with` is an *implicit* rule Laravel runs whether or not the value came —
        // which is the whole point. The two say different things and both have to be said.
        $conditional = [];

        if ($this->requiredWith !== null) {
            $conditional[] = 'required_with:'.$path($this->requiredWith);
        }

        // `required_if:fields.payment_method,bank_transfer` — the exact rule the payments
        // endpoint already states for the same file, said here about the same two fields.
        if ($this->requiredIf !== null) {
            $conditional[] = 'required_if:'.$path($this->requiredIf['key']).",{$this->requiredIf['value']}";
        }

        return match ($this->type) {
            // لا شيء: جملةٌ تُقرأ لا تُرسَل، فقاعدةٌ عليها قاعدةٌ على ما لا يصل.
            TransitionFieldType::Notice => [],
            TransitionFieldType::PrintColors => [],

            // The colours shape, as every other colours endpoint takes it — and a colour carries
            // its swatch or its press code, because a name alone is not a colour (§9).
            TransitionFieldType::PrintColorsInput => [
                $path($this->key) => [$presence, 'array', 'min:1', 'max:'.PrintColors::MAX],
                $path($this->key).'.*.name' => ['required', 'string', 'max:'.PrintColors::NAME_MAX],
                $path($this->key).'.*.code' => ['nullable', 'string', 'max:'.PrintColors::CODE_MAX],
                $path($this->key).'.*.hex' => [
                    'nullable',
                    'required_without:'.$path($this->key).'.*.code',
                    'string',
                    'regex:'.PrintColors::HEX_PATTERN,
                ],
            ],

            // A yes or nothing. What it permits is the domain's to decide, not this rule's.
            TransitionFieldType::Confirmation => [
                $path($this->key) => ['nullable', 'boolean'],
            ],

            // Required means ticked: `accepted` takes true, 1, "1", "true", "yes" and "on".
            TransitionFieldType::Checkbox => [
                $path($this->key) => $this->required ? ['accepted'] : ['nullable', 'boolean'],
            ],

            // A delivery city — never a branch, which would turn the move back into a pickup —
            // and a region that exists. Whether the region belongs to the city, and whether the
            // city needs one, is `ResolveOrderDestination`'s rule, the same one the edit form
            // answers to.
            TransitionFieldType::Destination => [
                $path($this->key) => [$presence, 'array'],
                $path($this->key).'.city_id' => [
                    'required',
                    'integer',
                    Rule::exists('cities', 'id')
                        ->where('fulfilment_type', FulfilmentType::Delivery->value)
                        ->withoutTrashed(),
                ],
                $path($this->key).'.region_id' => [
                    'nullable',
                    'integer',
                    Rule::exists('regions', 'id')->withoutTrashed(),
                ],
            ],

            TransitionFieldType::Text => [
                $path($this->key) => [$presence, 'string', 'max:1000'],
            ],
            TransitionFieldType::Number => [
                $path($this->key) => array_values(array_filter([
                    $presence,
                    ...$conditional,
                    'numeric',
                    // Three places at most, the scale every quantity column keeps: a fourth would
                    // be rounded away without anybody seeing it.
                    $this->whole ? null : 'decimal:0,3',
                    $this->min === null ? null : "min:{$this->min}",
                    $this->max === null ? null : "max:{$this->max}",
                    $this->whole ? 'regex:/^\d+(\.0+)?$/' : null,
                ])),
            ],
            TransitionFieldType::CustomerDesigns => [
                $path($this->key) => [$presence, 'array', ...($this->required ? ['min:1'] : [])],
                $path($this->key).'.*' => ['integer'],
            ],
            // **Three checks, and the middle one is the only one that matters.** `mimetypes`
            // reads the bytes; `mimes` reads the name and is a courtesy on top of it. Both come
            // from `media.payment_receipts`, which is the same list the field advertised — so an
            // app that pre-checked against it is never refused for a rule it could have seen.
            TransitionFieldType::File => [
                $path($this->key) => array_values(array_filter([
                    $presence,
                    ...$conditional,
                    'file',
                    'mimetypes:'.implode(',', (array) config('media.payment_receipts.mimetypes')),
                    $this->extensions === [] ? null : 'mimes:'.implode(',', $this->extensions),
                    $this->maxKilobytes === null ? null : "max:{$this->maxKilobytes}",
                ])),
            ],

            // Exactly the list the picker was handed, so a method left off the screen is a
            // method the endpoint has never heard of either.
            TransitionFieldType::PaymentMethod => [
                $path($this->key) => [
                    $presence,
                    ...$conditional,
                    'string',
                    Rule::in(array_column($this->options, 'value')),
                ],
            ],

            // withoutTrashed: a carrier removed from the list may not be chosen for a new
            // dispatch, which is the same answer the picker gives.
            TransitionFieldType::ShippingCompany => [
                $path($this->key) => [
                    $presence,
                    'integer',
                    Rule::exists('shipping_companies', 'id')->withoutTrashed(),
                ],
            ],

            // withoutTrashed, exactly as the carrier above: a vendor removed from the list may
            // not be given new work, which is the same answer the picker gives.
            TransitionFieldType::Vendor => [
                $path($this->key) => [
                    $presence,
                    'integer',
                    Rule::exists('vendors', 'id')->withoutTrashed(),
                ],
            ],

            // whereNull('deleted_at'), the same exists-rule purchase orders already use for a
            // warehouse: a deleted one may not be chosen for a new deduction.
            TransitionFieldType::Warehouse => [
                $path($this->key) => [
                    $presence,
                    'integer',
                    Rule::exists('warehouses', 'id')->whereNull('deleted_at'),
                ],
            ],

            // Whether the account fits the method is the treasury's rule, and it answers in its
            // own words under this same field; here only that it exists.
            TransitionFieldType::TreasuryAccount => [
                $path($this->key) => array_values(array_filter([
                    $presence,
                    'integer',
                    Rule::exists('treasury_accounts', 'id')->whereNull('deleted_at'),
                    // A required pick is one of the accounts offered — the settler's own (§٢٢), or
                    // the kind's own (§٢٤).
                    $this->required ? Rule::in(array_column($this->options, 'value')) : null,
                ])),
            ],
        };
    }

    /**
     * [$bag] as {@see rules()} takes it.
     *
     * @return array<string, string>
     */
    public function messages(?string $bag = 'fields'): array
    {
        $path = fn (string $key): string => $bag === null ? $key : "{$bag}.{$key}";

        if ($this->locked) {
            return [$path($this->key).'.prohibited' => $this->lockReason ?? "«{$this->label}» لا يُعدَّل هنا"];
        }

        return match ($this->type) {
            // لا رسائلَ لحقلٍ بلا قواعد — ولا يصل هنا إلا لأن الطلب يمشي على الحقول كلّها.
            TransitionFieldType::Notice => [],
            TransitionFieldType::PrintColors => [],

            TransitionFieldType::PrintColorsInput => [
                $path($this->key).'.required' => 'حدّد ألوان الطباعة قبل الانتقال إلى «قيد الطباعة»',
                $path($this->key).'.min' => 'حدّد ألوان الطباعة قبل الانتقال إلى «قيد الطباعة»',
                $path($this->key).'.max' => 'لا تزيد ألوان الطباعة على '.PrintColors::MAX,
                $path($this->key).'.*.name.required' => 'اسم اللون مطلوب',
                $path($this->key).'.*.hex.required_without' => 'اختر لون كل خانة',
                $path($this->key).'.*.hex.regex' => 'لون العيّنة يجب أن يكون بصيغة #RRGGBB',
            ],

            TransitionFieldType::CustomerDesigns => [
                $path($this->key).'.required' => "{$this->label} مطلوبة",
                $path($this->key).'.min' => "{$this->label} مطلوبة",
            ],
            TransitionFieldType::Text => [
                $path($this->key).'.required' => "{$this->label} مطلوب",
            ],
            TransitionFieldType::Number => [
                $path($this->key).'.required' => "{$this->label} مطلوب",
                $path($this->key).'.required_with' => "{$this->label} مطلوب مع تغيير الكمية",
                $path($this->key).'.numeric' => "{$this->label} يجب أن يكون رقماً",
                $path($this->key).'.min' => "{$this->label} لا يقل عن ".DecimalText::trim((string) ($this->min ?? 0)),
                // A bound a status change takes from the order; a plain ceiling everywhere else.
                $path($this->key).'.max' => $this->unit === null
                    ? "{$this->label} أكبر مما في الطلبية"
                    : "{$this->label} لا يزيد على ".DecimalText::trim((string) ($this->max ?? 0)),
                $path($this->key).'.decimal' => "{$this->label}: ثلاث خانات عشرية على الأكثر",
                // A count of pieces is whole for the same reason a deposit is, and says so in its
                // own words.
                $path($this->key).'.regex' => $this->unit === null
                    ? "{$this->label} بالدينار الكامل، بلا كسور"
                    : "{$this->label} بالعدد الكامل، بلا كسور",
            ],
            TransitionFieldType::File => [
                $path($this->key).'.required' => "{$this->label} مطلوب",
                $path($this->key).'.required_if' => "الدفع بحوالة يتطلب إرفاق {$this->label}",
                $path($this->key).'.file' => "{$this->label} يجب أن يكون ملفاً",
                $path($this->key).'.mimetypes' => "{$this->label} يجب أن يكون ملف PDF أو صورة",
                $path($this->key).'.mimes' => "{$this->label} يجب أن يكون بصيغة ".
                    implode(' أو ', array_map(mb_strtoupper(...), $this->extensions)),
                $path($this->key).'.max' => "حجم {$this->label} يجب ألا يتجاوز ".
                    (int) (($this->maxKilobytes ?? 0) / 1024).' ميجابايت',
            ],
            TransitionFieldType::PaymentMethod => [
                $path($this->key).'.required' => "{$this->label} مطلوبة",
                $path($this->key).'.required_with' => "{$this->label} مطلوبة مع المبلغ",
                $path($this->key).'.in' => "{$this->label} غير متاحة في تغيير الحالة",
            ],
            TransitionFieldType::ShippingCompany => [
                $path($this->key).'.required' => "{$this->label} مطلوبة",
                $path($this->key).'.exists' => 'شركة التوصيل المختارة غير موجودة',
            ],
            TransitionFieldType::Vendor => [
                $path($this->key).'.required' => 'قبول الطلبية يتطلب تحديد الوسيط الذي سيصنعها',
                $path($this->key).'.exists' => 'الوسيط المختار غير موجود',
            ],
            TransitionFieldType::Warehouse => [
                $path($this->key).'.required' => "{$this->label} مطلوب",
                $path($this->key).'.exists' => 'المخزن المختار غير موجود',
            ],
            TransitionFieldType::TreasuryAccount => [
                $path($this->key).'.required' => "اختر {$this->label}",
                $path($this->key).'.exists' => 'الحساب المختار غير موجود',
                $path($this->key).'.in' => "الحساب المختار ليس مما يُختار في «{$this->label}»",
            ],
            TransitionFieldType::Confirmation => [
                $path($this->key).'.boolean' => 'التأكيد يجب أن يكون نعم أو لا',
            ],
            // The sentence says what ticking it means, so the refusal reads as the next step.
            TransitionFieldType::Checkbox => [
                $path($this->key).'.accepted' => "ضع علامة على «{$this->label}» للمتابعة",
                $path($this->key).'.boolean' => "{$this->label}: نعم أو لا",
            ],
            TransitionFieldType::Destination => [
                $path($this->key).'.required' => 'اختر مدينة التوصيل',
                $path($this->key).'.city_id.required' => 'اختر مدينة التوصيل',
                $path($this->key).'.city_id.exists' => 'اختر مدينة توصيل، لا مكتب استلام',
                $path($this->key).'.region_id.exists' => 'المنطقة المختارة غير موجودة',
            ],
        };
    }
}
