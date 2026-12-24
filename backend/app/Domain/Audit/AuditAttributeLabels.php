<?php

declare(strict_types=1);

namespace App\Domain\Audit;

use App\Domain\Audit\Enums\AuditSubject;

/**
 * What to call each column in a history screen.
 *
 * A change is stored as the column that moved — `page_url`, `min_order_quantity` — because that
 * is what actually changed, and a log that stored a translated name would be a log that reworded
 * itself the day somebody edited a string. But `page_url` is not a thing anybody in a printing
 * shop in Tripoli has ever heard of, so the screen showing it was a screen of database keys.
 *
 * **The dictionary belongs here, on the side that owns the schema.** The alternative was a map
 * inside the Flutter app, and that one is wrong the first morning somebody adds a column: the
 * server would send it, the phone would have no entry, and there is no build that fails. Sent
 * with the entry, an unlabelled column is unlabelled everywhere at once — and
 * `AuditAttributeLabelsTest` reads the real tables and fails before it can ship.
 *
 * A column with no entry is not an error at read time. The client falls back to the raw name,
 * which is exactly what the screen showed before this file existed.
 */
final class AuditAttributeLabels
{
    /**
     * Columns that mean the same thing wherever they appear.
     *
     * `name` is deliberately **not** here: «اسم العميل» and «اسم المحل» sit in the same list on
     * the customer's screen, and one «الاسم» twice would be the ambiguity this file exists to
     * remove.
     *
     * @var array<string, string>
     */
    private const SHARED = [
        'code' => 'الكود',
        'phone' => 'رقم الهاتف',
        'notes' => 'ملاحظات',
        'is_active' => 'مفعّل',
        'sort_order' => 'الترتيب',
        'status' => 'الحالة',
        'latitude' => 'خط العرض',
        'longitude' => 'خط الطول',
        'darb_branch' => 'فرع درب',
        'fulfilment_type' => 'طريقة الاستلام',
        'pricing_unit' => 'وحدة التسعير',
        'delivery_price' => 'سعر التوصيل',
        'delivery_paid_by' => 'من يدفع التوصيل',
        'delivery_cost' => 'تكلفة التوصيل علينا',
        'delivery_cost_override' => 'تكلفة التوصيل المكتوبة يدوياً',

        // The warehouse and money vocabulary, which reads the same on a purchase order, an
        // arrival, a batch and a movement — the whole point of this list. Naming them per
        // subject would be the same word written nine times, and nine chances to differ.
        'quantity' => 'الكمية',
        'unit' => 'الوحدة',
        'unit_cost' => 'تكلفة الوحدة',
        'total_cost' => 'إجمالي التكلفة',
        'amount' => 'المبلغ',
        'cost_type' => 'نوع التكلفة',
        'warehouse_id' => 'المخزن',
        'vendor_id' => 'المورد',
        'stock_item_id' => 'المادة',
        // On a product it is «what this is made of», on a stock item «which material this is a
        // size of» — near enough the same sentence that one word serves both.
        'stock_item_group_id' => 'التصنيف',
        'product_variant_id' => 'المقاس',
        'order_id' => 'الطلبية',
        'recorded_by' => 'سجّلها',

        // The media layer, which is the same five columns on every model that stores a file.
        //
        // Named here and drawn nowhere: all but `original_filename` are stripped from the entry
        // by {@see AuditHiddenAttributes} before it is sent, because where the bytes are kept is
        // not what anybody opens a history to find out. The names stay because the columns are
        // still logged — the label is what the day somebody goes looking in `activity_log`
        // needs, and `AuditAttributeLabelsTest` asks every loggable column for one.
        'disk' => 'مكان التخزين',
        'path' => 'مسار الملف',
        'original_filename' => 'اسم الملف',
        'mime_type' => 'نوع الملف',
        'size_bytes' => 'حجم الملف',
        'checksum' => 'بصمة الملف',
        'width_px' => 'العرض بالبكسل',
        'height_px' => 'الارتفاع بالبكسل',
    ];

    /**
     * Keyed by {@see AuditSubject::value}. Wins over {@see SHARED} where both name a column.
     *
     * @var array<string, array<string, string>>
     */
    private const PER_SUBJECT = [
        'user' => [
            'name' => 'الاسم',
            'email' => 'البريد الإلكتروني',
            'email_verified_at' => 'تاريخ توثيق البريد',
            'employee_code' => 'الرقم الوظيفي',
            'salary' => 'الراتب',
            'auto_salary' => 'راتب تلقائي',
        ],
        'employee_service' => [
            'user_id' => 'الموظف',
            'service' => 'الخدمة',
            'suggested_price' => 'السعر المقترح',
        ],
        'role' => [
            'name' => 'اسم الدور',
            'guard_name' => 'نطاق الصلاحية',
        ],

        'customer' => [
            'name' => 'اسم العميل',
            'city_id' => 'مدينة العميل',
            'region_id' => 'منطقة العميل',
            'marketing_opt_out_at' => 'لا يرغب بالتواصل التسويقي منذ',
            'marketing_opt_out_by' => 'سجّل عدم الرغبة بالتواصل',
        ],
        'customer_shop' => [
            'customer_id' => 'العميل',
            'name' => 'اسم المحل',
            'city_id' => 'المدينة',
            'region_id' => 'المنطقة',
            'page_url' => 'رابط الصفحة',
            'business_field_id' => 'مجال العمل',
        ],
        'customer_social_link' => [
            'customer_id' => 'العميل',
            'url' => 'رابط التواصل',
        ],
        'customer_design' => [
            'customer_id' => 'العميل',
            'kind' => 'نوع التصميم',
            'label' => 'اسم التصميم',
            // Set by an approval and by nothing else. Null on a design an employee uploaded by
            // hand, which is what those rows are.
            'design_ticket_id' => 'تذكرة التصميم',
            'designer_user_id' => 'المصمم',
            'approved_at' => 'تاريخ الاعتماد',
            'print_colors' => 'ألوان الطباعة',
        ],
        'comment' => [
            'commentable_type' => 'نوع السجل',
            'commentable_id' => 'السجل',
            'user_id' => 'المستخدم',
            'body' => 'نص الملاحظة',
            'edited_at' => 'تاريخ التعديل',
        ],
        'business_field' => [
            'name' => 'اسم مجال العمل',
        ],

        'product' => [
            'name' => 'اسم المنتج',
            'is_instant_sale' => 'متاح للبيع الفوري',
            'slug' => 'المعرّف',
            'description' => 'الوصف',
            'features' => 'المزايا',
            'pricing_mode' => 'طريقة التسعير',
            'min_order_quantity' => 'أقل كمية للطلب',
            // «تصنيف المنتج» while a `category` column stood beside it; the word is free now.
            'product_category_id' => 'التصنيف',
        ],
        'product_category' => [
            'name' => 'اسم التصنيف',
            'description' => 'الوصف',
            'parent_id' => 'التصنيف الرئيسي',
            // Worth a history entry more than most: changing it changes the road every order
            // taken under this heading walks from that moment — see `ResolveOrderFlow`.
            'production_mode' => 'طريقة التنفيذ',
            // Three-state on purpose: null inherits from the parent heading, so «فارغ» in a
            // history entry means «كما الأب» rather than «لا».
            'is_investable' => 'قابل للاستثمار',
            // Four columns for one picture, and all four are read the same way by somebody
            // scanning a history: «تغيّرت الصورة». Naming them separately is what stops the
            // screen printing `image_path` at them.
            'image_disk' => 'قرص صورة التصنيف',
            'image_path' => 'مسار صورة التصنيف',
            'image_width_px' => 'عرض الصورة (بكسل)',
            'image_height_px' => 'ارتفاع الصورة (بكسل)',
        ],
        'product_variant' => [
            'product_id' => 'المنتج',
            'label' => 'المقاس',
            'width_cm' => 'العرض (سم)',
            'height_cm' => 'الارتفاع (سم)',
            // «من رفع التكلفة؟» is the question this history will be asked, and the answer moves
            // the margin on every وسيط order taken afterwards — see OUTSOURCED-PRODUCTS.md §6.
            'cost_price' => 'سعر التكلفة',
        ],
        // The material a family of shelves is made of. Renaming it renames every size of it, so
        // «اسم التصنيف» is the entry somebody scanning a history will see most often.
        'stock_item_group' => [
            'name' => 'اسم التصنيف',
            'default_unit' => 'وحدة التخزين الافتراضية',
            'description' => 'الوصف',
        ],
        // The shelf itself. `name` and the two dimensions are its own words rather than the
        // shared ones above, because «الاسم» on a stock item means the material — «كيس شحن» —
        // and the size beside it is what makes the row a shelf rather than a category.
        //
        // **`unit` is deliberately absent**, even though it is the most important column here.
        // The shared list above already names it «الوحدة», and a per-subject override would make
        // the word differ by one row — which is precisely what stops `AuditAttributeLabelsTest`
        // treating it as shared, and it would then be read as a claim that every *other* subject
        // has a `unit` column too. Same word everywhere, or it is not shared vocabulary.
        'stock_item' => [
            'name' => 'اسم المادة',
            'width_cm' => 'العرض (سم)',
            'height_cm' => 'الارتفاع (سم)',
            'description' => 'الوصف',
        ],
        'product_price_tier' => [
            'product_variant_id' => 'المقاس',
            'min_quantity' => 'ابتداءً من كمية',
            'unit_price' => 'سعر القطعة',
        ],
        'product_image' => [
            'product_id' => 'المنتج',
            'alt_text' => 'النص البديل',
            'is_primary' => 'الصورة الرئيسية',
        ],

        'city' => [
            'name' => 'اسم المدينة',
            'is_region_required' => 'المنطقة إلزامية',
            'nawris_government_id' => 'محافظة نورس',
            'nawris_government_remote_id' => 'رقم محافظة نورس',
            // Branch settings — INSTANT-ORDERS-PLAN.md §8.
            'is_branch_active' => 'الفرع نشط',
            'default_warehouse_id' => 'المخزن الافتراضي للفرع',
            'bank_transfer_account_id' => 'حساب الحوالة للفرع',
            'bank_card_account_id' => 'حساب البطاقة للفرع',
        ],
        'region' => [
            'city_id' => 'المدينة',
            'name' => 'اسم المنطقة',
            'nawris_area_id' => 'منطقة نورس',
            'nawris_area_remote_id' => 'رقم منطقة نورس',
        ],
        'shipping_company' => [
            'name' => 'اسم شركة التوصيل',
            // **«المبدئية» rather than «الافتراضية»**: this is the company the dispatch form
            // opens on, and at most one live company may hold it — a partial unique index says
            // so, and `UpdateShippingCompany` *moves* the flag rather than duplicating it. So a
            // history screen shows this column changing on two rows for one decision, and the
            // word has to read as «التي تُقترح أولاً» rather than as a setting on one company.
            'is_default' => 'الشركة المبدئية',
        ],

        'nawris_settlement_import' => [
            'file_name' => 'اسم الملف',
            'client_token' => 'رمز العملية',
            'imported_by' => 'نفّذها',
            'rows_count' => 'عدد الصفوف',
            'orders_count' => 'عدد الطلبيات',
            'settled_count' => 'ما سُوّي',
            'skipped_count' => 'ما كان مسوّى',
            'rejected_count' => 'ما لم يتحرك',
            'left_out_count' => 'ما تُرك لتحويل لاحق',
            'warnings_count' => 'عدد التنبيهات',
            'total_held' => 'ما عند النورس',
            'received_amount' => 'المبلغ المستلم',
            'fee_total' => 'ما احتفظ به النورس',
            'difference_reason' => 'سبب الفرق',
        ],
        'nawris_settlement_import_item' => [
            'nawris_settlement_import_id' => 'الدفعة',
            'row_number' => 'رقم الصف',
            'raw_status' => 'الحالة في الملف',
            'raw_code' => 'الكود في الملف',
            'raw_receiver' => 'المستلم في الملف',
            'order_code' => 'كود الطلبية',
            'previous_status' => 'الحالة السابقة',
            'outcome' => 'النتيجة',
            'reason_code' => 'رمز السبب',
            'reason' => 'السبب',
            'warnings' => 'التنبيهات',
            'held_amount' => 'ما عند النورس',
            'fee_amount' => 'ما احتفظ به النورس',
        ],

        // The carrier side. Everything Nawris knows a parcel by, in their words and ours — a
        // history screen here is read by whoever is chasing a parcel, not by a developer.
        'nawris_parcel' => [
            // **`code` is deliberately absent**, and the shared «الكود» serves it. Overriding it
            // here would make the word differ by one row, which is exactly what stops
            // `AuditAttributeLabelsTest` treating `code` as shared vocabulary — and every table
            // without one would then be read as a table missing a label. The `unit` note above
            // records the same trap.
            'reference' => 'مرجعنا لدى نورس',
            'bar_code' => 'الباركود',
            'government' => 'المحافظة',
            'area' => 'المنطقة',
            'amount_to_collect' => 'المبلغ المطلوب تحصيله',
            'delivery_price_deducted' => 'أجرة التوصيل المخصومة',
            'collected_amount' => 'المبلغ المحصّل',
            'carrier_fee' => 'أجرة نورس',
            'shipment_on_sender' => 'من يدفع أجرة نورس',
            'payer_at_dispatch' => 'من يدفع أجرة نورس عند الإرسال',
            'payer_sent' => 'من يدفع أجرة نورس كما أبلغناها',
            'payer_sent_at' => 'تاريخ إبلاغ نورس بمن يدفع أجرتها',
            'sync_failed_at' => 'تاريخ رفض نورس لتعديل المبلغ',
            'sync_error' => 'سبب رفض نورس',
            'door_amount' => 'مبلغ نورس عند الباب',
            'remote_status_code' => 'رمز حالة نورس',
            'remote_status_text' => 'حالة نورس',
            'shipping_company_id' => 'شركة التوصيل',
            'conflict_raised_at' => 'تاريخ رفع التعارض',
            'conflict_resolved_at' => 'تاريخ إغلاق التعارض',
            'dispatched_at' => 'تاريخ التسليم للناقل',
            'closed_at' => 'تاريخ إغلاق الطرد',
        ],
        'nawris_geography_change' => [
            'run_id' => 'جولة المزامنة',
            'kind' => 'نوع التغيير',
            'status' => 'الحالة',
            'city_id' => 'المدينة',
            'region_id' => 'المنطقة',
            'old_name' => 'الاسم السابق',
            'new_name' => 'الاسم الجديد',
            'old_remote_id' => 'الرقم السابق',
            'new_remote_id' => 'الرقم الجديد',
            'affected_orders' => 'الطلبيات المتأثرة',
            'fingerprint' => 'البصمة',
            'decided_by' => 'من قرّر',
            'decided_at' => 'تاريخ القرار',
        ],
        'nawris_parcel_order' => [
            'nawris_parcel_id' => 'الطرد',
            'amount_to_collect' => 'حصة الطلبية من التحصيل',
        ],

        'order_bundle' => [
            'customer_id' => 'العميل',
            'client_token' => 'رمز الإرسال',
            'created_by' => 'أنشأها',
        ],

        'print_schedule' => [
            'number' => 'رقم الجدول',
            'version' => 'النسخة',
            'opened_by' => 'فتحه',
            'opened_at' => 'تاريخ الفتح',
            'closed_by' => 'أغلقه',
            'closed_at' => 'تاريخ الإغلاق',
            'orders_total' => 'عدد الطلبيات',
            'orders_completed' => 'الطلبيات المكتملة',
            'carried_over_count' => 'المرحَّلة',
            'bags_total' => 'إجمالي الأكياس',
            'bags_printed' => 'الأكياس المطبوعة',
            'kilos_total' => 'إجمالي الكيلوغرامات',
            'kilos_printed' => 'الكيلوغرامات المطبوعة',
        ],

        'print_schedule_entry' => [
            'print_schedule_id' => 'الجدول',
            'order_id' => 'الطلبية',
            'position' => 'الترتيب',
            'carried_from_entry_id' => 'مرحَّلة من',
            'added_by' => 'أضافها',
            'status_at_close' => 'الحالة عند الإغلاق',
            'completed_at_close' => 'مكتملة عند الإغلاق',
            'bags_at_close' => 'الأكياس عند الإغلاق',
            'kilos_at_close' => 'الكيلوغرامات عند الإغلاق',
            'carried_over' => 'مرحَّلة',
        ],

        'order' => [
            'order_bundle_id' => 'المجموعة',
            'order_type' => 'نوع الطلبية',
            'customer_id' => 'العميل',
            'customer_shop_id' => 'المحل',
            'customer_shop_name' => 'اسم المحل',
            // «من غيّر المورد؟» on a job already sent out is a question somebody will ask, and
            // the pair is stored the way the branch above is — an id and the name at the time.
            'vendor_id' => 'المورد',
            'vendor_name' => 'اسم المورد',
            'city_id' => 'المدينة',
            'city_name' => 'اسم المدينة',
            'region_id' => 'المنطقة',
            'region_name' => 'اسم المنطقة',
            'design_source' => 'مصدر التصميم',
            'is_urgent' => 'مستعجلة',
            'recipient_name' => 'اسم المستلم',
            'recipient_phone' => 'هاتف المستلم',
            'address_details' => 'تفاصيل العنوان',
            'items_total' => 'إجمالي البنود',
            'design_fee' => 'أجرة التصميم',
            'design_fee_set_at' => 'تاريخ تحديد أجرة التصميم',
            'design_fee_set_by' => 'حدّد أجرة التصميم',
            'discount' => 'الخصم',
            'additional_cost' => 'التكلفة الإضافية',
            'additional_cost_reason' => 'سبب التكلفة الإضافية',
            'additional_cost_note' => 'ملاحظة التكلفة الإضافية',
            'is_compensation' => 'طلبية تعويض',
            'compensation_reason' => 'سبب التعويض',
            'compensation_note' => 'ملاحظة التعويض',
            'compensates_order_id' => 'الطلبية الأصلية',
            'grand_total' => 'الإجمالي',
            'shipping_company' => 'شركة الشحن',
            'tracking_number' => 'رقم التتبّع',
            'courier_name' => 'اسم المندوب',
            'placed_at' => 'تاريخ الطلب',
            'preparing_started_at' => 'بدء التجهيز',
            'ready_to_print_at' => 'تاريخ الجاهزية للطباعة',
            'design_started_at' => 'بدء التصميم',
            'printing_started_at' => 'بدء الطباعة',
            'manufacturing_started_at' => 'بدء التصنيع لدى المورد',
            'ready_at' => 'تاريخ الجاهزية',
            // Not a second «تاريخ الجاهزية»: that one says the bags exist, this one says a person
            // told the customer so — a fact from outside this system, here only because somebody
            // recorded it. See ORDER-READY-MESSAGE.md.
            'ready_message_sent_at' => 'تاريخ إرسال رسالة الجاهزية',
            'ready_message_sent_by' => 'مَن أرسل رسالة الجاهزية',
            // The return-side twin, cleared on every new return — ORDER-RETURN-MESSAGE.md.
            'return_message_sent_at' => 'تاريخ التواصل مع الزبون عن الراجع',
            'return_message_sent_by' => 'مَن تواصل مع الزبون عن الراجع',
            // Cleared on every entry into «قيد التصميم» — OUTSOURCED-PRODUCTS.md §10.
            'vendor_message_sent_at' => 'تاريخ إرسال رسالة المورد',
            'vendor_message_sent_by' => 'مَن أرسل رسالة المورد',
            'dispatched_at' => 'تاريخ الإرسال',
            'delivered_at' => 'تاريخ التسليم',
            'returned_at' => 'تاريخ الإرجاع',
            'cancelled_at' => 'تاريخ الإلغاء',
            'cancellation_reason' => 'سبب الإلغاء',
            'request_rejected_at' => 'تاريخ رفض الطلب',
            // Named apart from «سبب الإلغاء» on the history screen for the same reason it is a
            // separate column: one is why we wrote an order off, the other is what we told the
            // customer when we would not take theirs.
            'rejection_reason' => 'سبب رفض الطلب',
            // لا يصل السجلَّ عملياً — `MarkOrderNotesRead` يحفظه بلا أحداث — واسمه هنا لأن كل عمودٍ
            // يمكن أن يُسجَّل له اسم.
            'customer_read_transition_id' => 'آخر ملاحظةٍ قرأها العميل',
            'created_by' => 'أنشأها',
            'paid_amount' => 'المدفوع',
            // ── العربون ──────────────────────────────────────────────────────────────────
            // **«المتوقَّع» في الاسم لا زينةٌ فيه.** هذا ما اتُّفق عليه لا مالٌ تحرّك، وسطرٌ في
            // السجل يقرأ «العربون ٢٥٠» بجوار «المدفوع» كان سيُفهم قبضاً. انظر ORDER-DEPOSIT.md §٢.
            'deposit_expected_amount' => 'قيمة العربون المتوقَّعة',
            'deposit_expected_method' => 'وسيلة دفع العربون المتوقَّعة',
            // متى **قيل** إنه دُفع، ومَن قاله. الاسمان مقصودان: الادّعاء غير التأكيد تحته.
            'deposit_paid_at' => 'تاريخ إعلان دفع العربون',
            'deposit_claimed_by' => 'مَن أعلن دفع العربون',
            'deposit_payment_id' => 'قيد العربون في السجل',
            // والتأكيد: شهادة موظفٍ ثانٍ أنّ المال في الحساب فعلاً — ولا يضعها إلا إنسان.
            'is_deposit_received' => 'تأكيد استلام العربون',
            'deposit_confirmed_at' => 'تاريخ تأكيد استلام العربون',
            'deposit_confirmed_by' => 'مَن أكّد استلام العربون',
            'written_off_amount' => 'المشطوب',
            'carrier_settled_amount' => 'المسدَّد لدى الناقل',
            'excess_amount' => 'الزائد للزبون',
            'carrier_collection_recorded_at' => 'تاريخ تسجيل تحصيل الناقل',
            'collected_amount' => 'المبلغ المحصّل',
            'settled_at' => 'تاريخ التسوية',
            // «شركة التوصيل» beside the older free-text `shipping_company`، وهما لا يجتمعان في
            // صفٍّ واحد: أحدهما اسمٌ مكتوب باليد والآخر الشركة المسجّلة عندنا.
            'shipping_company_id' => 'شركة التوصيل',
            'courier_phone' => 'هاتف المندوب',
            'stock_deducted_at' => 'تاريخ خصم المخزون',
            // **Not a second «تاريخ خصم المخزون», and the difference is the whole of why the
            // column exists.** `stock_deducted_at` remembers that goods left this order once and
            // is never cleared; this one says the *archive* is holding goods it gave back, and
            // the restore clears it on the way out. A reader of the history needs to tell the two
            // apart, so the label names the delete rather than the stock.
            'delete_returned_stock_at' => 'تاريخ إعادة المخزون عند الحذف',
            'stock_redrawn_at' => 'تاريخ سحب المخزون مرة ثانية عند الاستعادة',
            'fulfillment_warehouse_id' => 'مخزن التنفيذ',
            'total_cogs' => 'إجمالي تكلفة البضاعة',
            'client_token' => 'رمز الإرسال',
            // Its *values* need no dictionary: `OrderFlow` names itself, and AuditValueLabels
            // translates any enum-cast column whose enum can — so a history row reads «بلا تصميم
            // وطباعة» rather than `no_production`.
            'production_flow' => 'مسار التنفيذ',
        ],
        'order_item' => [
            'order_id' => 'الطلبية',
            'product_id' => 'المنتج',
            'product_name' => 'اسم المنتج',
            'product_variant_id' => 'المقاس',
            'variant_label' => 'اسم المقاس',
            'quantity' => 'الكمية',
            'unit_price' => 'سعر الوحدة',
            'line_total' => 'إجمالي البند',
            'shortage_quantity' => 'الكمية الناقصة',
            // **The same gap in the unit the warehouse counts**, and the one «النواقص» chases:
            // the column above is what comes off the invoice, this is what gets bought and
            // shelved. Empty wherever the two units agree. The distinction `warehouse_quantity`
            // below already draws, worded to match.
            'shortage_warehouse_quantity' => 'الكمية الناقصة من المخزن',
            'undelivered_quantity' => 'الكمية غير المستلمة',
            'undelivered_disposition' => 'مصير الكمية غير المستلمة',
            // In the shelf's unit, not the line's — it is what actually went back on the shelf.
            'restocked_quantity' => 'الكمية المعادة إلى المخزن',
            'warehouse_quantity' => 'الكمية من المخزن',
            // What a vendor charged us for this line, recognised when the job came back — see
            // OUTSOURCED-PRODUCTS.md §6. The rate behind it is `unit_cost`, which the shared
            // dictionary above already names.
            'outsourcing_cost' => 'تكلفة التنفيذ لدى المورد',
            'material_cost' => 'تكلفة الخامات',
            // The two halves سعر السادة split «تكلفة الخامات» into: what the press paid for the
            // plain bags, and what those bags cost the business. Equal on every line that bought
            // nothing off an investor, which is most of them.
            'material_cost_actual' => 'التكلفة الفعلية للخامات',
            'stock_purchased_at' => 'وقت شراء الخامات من الصفقة',
            'labor_cost' => 'تكلفة العمالة',
            'overhead_cost' => 'التكاليف غير المباشرة',
            'cogs' => 'تكلفة البضاعة',
            'fulfillment_stock_movement_id' => 'حركة الصرف المخزني',
        ],
        'order_payment' => [
            'type' => 'نوع الدفعة',
            'method' => 'طريقة الدفع',
            'treasury_account_id' => 'الحساب',
            'reference' => 'المرجع',
            'paid_at' => 'تاريخ الدفع',
            // The reversal, not the reversed: a payment is never edited, it is undone by a
            // second row pointing back at the first. See PAYMENTS-DESIGN.md.
            'reverses_payment_id' => 'تعكس الدفعة',
            'excess_amount' => 'الزائد عن المتبقي',
            'requires_review' => 'تحتاج مراجعة',
            'reviewed_at' => 'تاريخ المراجعة',
            'reviewed_by' => 'راجعها',
            'receipt_disk' => 'مكان تخزين الإيصال',
            'receipt_path' => 'مسار الإيصال',
            'receipt_original_filename' => 'اسم ملف الإيصال',
            'receipt_size_bytes' => 'حجم الإيصال',
            'receipt_checksum' => 'بصمة الإيصال',
        ],
        'manufacturing_cost_rate' => [
            'product_id' => 'المنتج',
            'rate_per_unit' => 'التكلفة للوحدة',
        ],
        // INSTANT-PRICES-HANDOVER.md §4.1.
        'instant_price_revision' => [
            'product_id' => 'المنتج',
            'snapshot' => 'الأسعار',
            'is_initial' => 'أول سعر مسجّل',
            'changed_by' => 'عدّلها',
        ],
        'instant_price_acknowledgement' => [
            'user_id' => 'الموظف',
            'product_id' => 'المنتج',
            'instant_price_revision_id' => 'تحديث السعر',
            'acknowledged_at' => 'وقت الاطلاع',
        ],
        'production_cost_entry' => [
            'order_item_id' => 'بند الطلبية',
            'rate' => 'المعدّل',
            'incurred_at' => 'تاريخ التكلفة',
            'reverses_entry_id' => 'يعكس القيد',
        ],
        'order_design' => [
            'order_id' => 'الطلبية',
            'customer_design_id' => 'التصميم',
            'version' => 'الإصدار',
            // Which image of the version — DESIGN-VERSION-IMAGES.md.
            'face' => 'رقم الصورة',
            'rejection_reason' => 'سبب الرفض',
            'reviewed_at' => 'تاريخ المراجعة',
            'reviewed_by' => 'راجعها',
            // This order's copy — what the press reads, and what it was printed in.
            'print_colors' => 'ألوان الطباعة',
        ],
        'order_status_transition' => [
            'order_id' => 'الطلبية',
            'from_status' => 'من حالة',
            'to_status' => 'إلى حالة',
            'reason' => 'السبب',
            'user_id' => 'المستخدم',
            'undoes_transition_id' => 'تتراجع عن الحركة',
            'effects' => 'أثر الحركة',
        ],
        // "Manage order lines" — one row per changed line, written once. See OrderLineEdit.
        'order_line_edit' => [
            'order_item_id' => 'البند',
            'user_id' => 'المستخدم',
            'order_status' => 'حالة الطلبية وقتها',
            'old_quantity' => 'الكمية قبل',
            'new_quantity' => 'الكمية بعد',
            'old_stock_quantity' => 'الكمية من المخزن قبل',
            'new_stock_quantity' => 'الكمية من المخزن بعد',
            'old_unit_price' => 'سعر الوحدة قبل',
            'new_unit_price' => 'سعر الوحدة بعد',
            'old_line_total' => 'إجمالي البند قبل',
            'new_line_total' => 'إجمالي البند بعد',
            'old_grand_total' => 'إجمالي الطلبية قبل',
            'new_grand_total' => 'إجمالي الطلبية بعد',
        ],

        'warehouse' => [
            'name' => 'اسم المخزن',
            'type' => 'نوع المخزن',
            'location' => 'الموقع',
        ],
        'warehouse_stock' => [
            'low_stock_threshold' => 'حدّ التنبيه',
        ],
        'stock_movement' => [
            'from_warehouse_id' => 'من مخزن',
            'to_warehouse_id' => 'إلى مخزن',
            'movement_type' => 'نوع الحركة',
            'reference_id' => 'المرجع',
            'employee_id' => 'الموظف',
            'reverses_movement_id' => 'تعكس الحركة',
            'adjustment_reason' => 'نوع النقص',
            'purchased_layers_to_company' => 'ما اشترته المطبعة ذهب للشركة',
        ],
        'stock_batch' => [
            'source_type' => 'مصدر الدفعة',
            'investor_deal_id' => 'صفقة المستثمر',
            // Copied from the deal when the layer opens, and frozen there: what the press pays
            // for a unit of it.
            'printing_sale_price' => 'سعر البيع للطباعة',
            'stock_arrival_item_id' => 'بند التوريد',
            'stock_movement_id' => 'الحركة المخزنية',
            'split_from_batch_id' => 'مقسومة من دفعة',
            'quantity_received' => 'الكمية المستلمة',
            'quantity_remaining' => 'الكمية المتبقية',
            'received_at' => 'تاريخ الاستلام',
            'revalued_at' => 'تاريخ تعديل التكلفة',
        ],
        'stock_batch_consumption' => [
            'stock_batch_id' => 'دفعة التكلفة',
            'stock_movement_id' => 'الحركة المخزنية',
        ],
        'stock_batch_revaluation' => [
            'stock_batch_id' => 'دفعة التكلفة',
            'user_id' => 'المستخدم',
            'old_unit_cost' => 'التكلفة السابقة',
            'new_unit_cost' => 'التكلفة الجديدة',
            'reason' => 'سبب التعديل',
        ],

        'vendor' => [
            'name' => 'اسم المورد',
            'contact_person' => 'مسؤول التواصل',
            'email' => 'البريد الإلكتروني',
            'address' => 'العنوان',
        ],
        'stock_arrival' => [
            'received_by' => 'استلمها',
            'invoice_number' => 'رقم الفاتورة',
            'purchase_order_id' => 'أمر الشراء',
            'reversed_at' => 'تاريخ التراجع',
            'reversed_by' => 'تراجع عنها',
            'reversal_reason' => 'سبب التراجع',
        ],
        'stock_arrival_item' => [
            'stock_arrival_id' => 'التوريد',
            'stock_movement_id' => 'الحركة المخزنية',
        ],

        'purchase_order' => [
            'predates_treasury' => 'سابق لنظام الحسابات',
            'currency' => 'العملة',
            'arrival_rate' => 'سعر الصرف عند الاستلام',
            'funding_rate' => 'سعر الصرف عند التمويل',
            'order_date' => 'تاريخ الأمر',
            'expected_date' => 'التاريخ المتوقع',
            'total_amount' => 'الإجمالي',
            // Part of `total_amount`, not on top of it: every line's final cost already carries
            // its share. The wording says «منها» for that reason, as the detail screen does.
            'total_additional_cost' => 'منها تكاليف إضافية',
            'vendor_amount' => 'المستحق للمورد',
        ],
        'purchase_order_item' => [
            'purchase_order_id' => 'أمر الشراء',
            'quantity_ordered' => 'الكمية المطلوبة',
            'quantity_received' => 'الكمية المستلمة',
            // «الأساسية» is what the vendor invoiced; «النهائية» is what the goods landed at
            // once delivery and customs were spread over the lines. A history screen that
            // called both «التكلفة» would show a cost changing for no visible reason.
            'base_total_cost' => 'التكلفة الأساسية',
            'base_unit_cost' => 'تكلفة الوحدة الأساسية',
            'allocated_additional_cost' => 'حصة التكاليف الإضافية',
            'final_unit_cost' => 'تكلفة الوحدة النهائية',
            'final_total_cost' => 'التكلفة النهائية',
            'funded_cost' => 'تكلفة التمويل بالدينار',
            'arrival_additional_cost' => 'حصة تكاليف الوصول',
            'landed_unit_cost' => 'تكلفة الوحدة عند الاستلام',
        ],
        'purchase_order_additional_cost' => [
            'purchase_order_id' => 'أمر الشراء',
            'currency' => 'العملة',
            // Not the shared «الاسم»: this names what the charge was for — التوصيل، الجمارك —
            // which is what the form asks for and what the invoice calls it.
            'name' => 'البيان',
            'stock_arrival_id' => 'الشحنة',
            'treasury_account_id' => 'دُفعت من',
            'recorded_by' => 'سجّلها',
        ],
        'purchase_order_cost_refund' => [
            'additional_cost_id' => 'التكلفة',
            'reason' => 'سبب الاسترداد',
            'reversed_at' => 'تاريخ التراجع',
            'reversed_by' => 'تراجع عنه',
            'reversal_reason' => 'سبب التراجع',
        ],
        'purchase_order_return' => [
            'purchase_order_id' => 'أمر الشراء',
            'currency' => 'العملة',
            'refund_mode' => 'طريقة احتساب الاسترداد',
            'refund_amount' => 'مبلغ الاسترداد',
            'stock_value' => 'قيمة البضاعة',
            'lost_value' => 'الخسارة',
            'loss_borne_by' => 'من يتحمّل الخسارة',
            'fund_lost_value' => 'خسارة بضاعة الصندوق',
            'rate' => 'سعر الصرف',
            'reason' => 'سبب الإرجاع',
            'returned_at' => 'تاريخ الإرجاع',
            'client_token' => 'رمز الإرسال',
            'reversed_at' => 'تاريخ التراجع',
            'reversed_by' => 'تراجع عنه',
            'reversal_reason' => 'سبب التراجع',
        ],
        'purchase_order_return_item' => [
            'purchase_order_return_id' => 'المرتجع',
            'purchase_order_item_id' => 'بند أمر الشراء',
            'unit_price' => 'سعر الوحدة',
            'unit_cost_share' => 'حصة الوحدة من التكاليف',
            'refund_amount' => 'مبلغ الاسترداد',
            'stock_value' => 'قيمة البضاعة',
            'arrival_movement_id' => 'حركة التوريد',
            'stock_movement_id' => 'الحركة المخزنية',
        ],
        'investor' => [
            'name' => 'اسم المستثمر',
            'user_id' => 'حساب الدخول',
            'created_by' => 'أضافه',
            'auto_reinvest_profit' => 'إعادة استثمار الأرباح تلقائياً',
            'auto_reinvest_since' => 'إعادة الاستثمار مفعّلة منذ',
        ],
        'investor_deal' => [
            'product_id' => 'المنتج',
            // The order the deal was born from. Empty on one assembled by hand out of several.
            'purchase_order_id' => 'أمر الشراء',
            // Frozen once the deal opens: it is the arrangement the investors agreed to, and
            // moving it afterwards would rewrite what somebody has already been paid against.
            'investor_profit_share_percent' => 'نسبة المستثمرين من الربح',
            // Both derived at funding and frozen with it: what the company put in beyond the
            // investors, and the share of the goods their money bought.
            'company_stake' => 'حصة الشركة',
            'investor_funded_percent' => 'نسبة المستثمرين من البضاعة',
            // Frozen with them, and the term that decides which road this deal earns on: set, the
            // press buys its plain stock at the shelf; null, its investors ride the sale itself.
            'printing_sale_price' => 'سعر بيع السادة للطباعة',
            'opened_on' => 'تاريخ الصفقة',
            'opened_at' => 'وقت الفتح',
            'closed_at' => 'وقت الإغلاق',
            'folded_into_fund_at' => 'وقت دخولها الصندوق',
            'cancellation_reason' => 'سبب الإلغاء',
            'created_by' => 'أنشأها',
        ],
        'investor_deal_item' => [
            'investor_deal_id' => 'الصفقة',
            'quantity_expected' => 'الكمية المتوقعة',
            'expected_unit_cost' => 'تكلفة الوحدة المتوقعة',
            'expected_unit_price' => 'سعر البيع المتوقع',
        ],
        'investor_deal_share' => [
            'investor_deal_id' => 'الصفقة',
            'investor_id' => 'المستثمر',
            // The subscription the percentage was agreed against — not what arrived, which is a
            // walk of the wallet ledger and is shown beside it rather than merged with it.
            'committed_amount' => 'رأس المال المتعهَّد به',
            'share_percent' => 'النسبة من حصة المستثمرين',
            'joined_at' => 'تاريخ الانضمام',
        ],
        'investor_deal_supply' => [
            'investor_deal_id' => 'الصفقة',
            'source_type' => 'نوع المستند',
            'source_id' => 'رقم المستند',
            // سعر السادة لهذا الرفّ وحده. على السطر لا على الصفقة، لأن الصندوق صفقةٌ واحدةٌ
            // أبداً — وعمودٌ عليه كان سعراً واحداً لكل مادةٍ يملكها ما دام.
            'printing_sale_price' => 'سعر بيع السادة للطباعة',
            'claimed_by' => 'أقرّها',
        ],
        'investor_deal_expense' => [
            'investor_deal_id' => 'الصفقة',
            'treasury_account_id' => 'الحساب',
            'kind' => 'نوع المصروف',
            'name' => 'بيان المصروف',
            // The column somebody must be able to see change: a landed cost is already inside
            // the goods, so it is logged and never subtracted a second time.
            'is_landed' => 'داخل تكلفة البضاعة',
            'incurred_on' => 'تاريخ المصروف',
            'source_type' => 'نوع المستند',
            'source_id' => 'رقم المستند',
            'reverses_expense_id' => 'يعكس المصروف',
            'purchase_order_id' => 'أمر الشراء',
            'landed_through_consumption_id' => 'آخر سحب قبل التوزيع',
        ],
        // حصةُ مصروفٍ على البضاعة — Docs/investor-deals/FUND-EXPENSE-ON-GOODS.md.
        'fund_expense_charge' => [
            'investor_deal_expense_id' => 'المصروف',
            'kind' => 'على ماذا وقع',
            'stock_batch_id' => 'دفعة المخزون',
            'stock_movement_id' => 'الحركة',
            'unit_amount' => 'الفرق في تكلفة الوحدة',
            'unit_cost_before' => 'تكلفة الوحدة قبل المصروف',
            'charged_on' => 'يوم الحصة',
            'investment_period_id' => 'الفترة',
            'reverses_charge_id' => 'تعكس الحصة',
        ],
        'investor_wallet_entry' => [
            'investor_id' => 'المستثمر',
            'treasury_account_id' => 'الحساب',
            'investor_deal_id' => 'الصفقة',
            'type' => 'نوع الحركة',
            'method' => 'طريقة الدفع',
            'reference' => 'المرجع',
            'source_type' => 'نوع المصدر',
            'source_id' => 'رقم المصدر',
            'source_sequence' => 'رقم المحاولة على المصدر',
            'occurred_at' => 'تاريخ الحركة',
            'reverses_entry_id' => 'تعكس الحركة',
            'investment_period_id' => 'الفترة',
        ],
        // «متابعة العملاء» — CUSTOMER-FOLLOWUP-PLAN.md.
        'customer_followup' => [
            'customer_id' => 'العميل',
            'reason' => 'سبب المتابعة',
            'assignee_id' => 'الموظف',
            'due_on' => 'موعد المهمة',
            'agreed_on' => 'الموعد المتفق عليه',
            'outcome' => 'النتيجة',
            'cancel_reason' => 'سبب الإلغاء',
            'no_answer_count' => 'مرات «لم يرد»',
            'closed_at' => 'أُغلقت في',
            'closed_by' => 'أغلقها',
        ],
        'customer_followup_attempt' => [
            'customer_id' => 'العميل',
            'followup_id' => 'المهمة',
            'reason' => 'سبب المتابعة',
            'user_id' => 'الموظف',
            'outcome' => 'النتيجة',
            'note' => 'الملاحظة',
            'callback_on' => 'موعد المتابعة',
            'contacted_at' => 'وقت التواصل',
        ],
        // «محفظة الزبون» — Docs/payments/CUSTOMER-WALLET.md. Nothing here is ever edited; the
        // history says who wrote each row and when.
        'customer_wallet_entry' => [
            'customer_id' => 'العميل',
            'type' => 'نوع الحركة',
            'method' => 'طريقة الشحن',
            'treasury_account_id' => 'الحساب',
            'order_id' => 'الطلبية',
            'order_payment_id' => 'دفعة الطلبية',
            'reference' => 'المرجع',
            'occurred_at' => 'تاريخ الحركة',
            'reverses_entry_id' => 'تعكس الحركة',
            'client_token' => 'رمز الإرسال',
            'receipt_disk' => 'مكان تخزين الإيصال',
            'receipt_path' => 'مسار الإيصال',
            'receipt_original_filename' => 'اسم ملف الإيصال',
            'receipt_size_bytes' => 'حجم الإيصال',
            'receipt_checksum' => 'بصمة الإيصال',
        ],
        // «محفظة الموظف» — EMPLOYEE-WALLET-DESIGN. لا سطر يُعدَّل؛ السجلُّ يقول من كتب ومتى.
        'employee_wallet_entry' => [
            'user_id' => 'الموظف',
            'type' => 'نوع الحركة',
            'method' => 'الطريقة',
            'treasury_account_id' => 'الحساب',
            'expense_category_id' => 'التصنيف',
            'treasury_operation_id' => 'عملية المصروف',
            'reference' => 'المرجع',
            'occurred_at' => 'تاريخ الحركة',
            'reverses_entry_id' => 'تعكس الحركة',
            'client_token' => 'رمز الإرسال',
            'receipt_disk' => 'مكان تخزين الإيصال',
            'receipt_path' => 'مسار الإيصال',
            'receipt_original_filename' => 'اسم ملف الإيصال',
            'receipt_size_bytes' => 'حجم الإيصال',
            'receipt_checksum' => 'بصمة الإيصال',
        ],
        // Asking for money from the wallet, and where to send it. Account numbers are masked before
        // they reach the trail.
        'employee_withdrawal_request' => [
            'user_id' => 'الموظف',
            'method' => 'الطريقة',
            'bank_name' => 'المصرف',
            'account_name' => 'اسم صاحب الحساب',
            'account_number' => 'رقم الحساب',
            'note' => 'ملاحظة الموظف',
            'decided_by' => 'بتّ فيه',
            'decided_at' => 'تاريخ البتّ',
            'rejection_reason' => 'سبب الرفض',
            'entry_id' => 'حركة الصرف',
            'client_token' => 'رمز الإرسال',
            'decision_token' => 'رمز الاعتماد',
        ],
        'employee_bank_account' => [
            'user_id' => 'الموظف',
            'account_name' => 'اسم صاحب الحساب',
            'bank_name' => 'المصرف',
            'iban' => 'رقم الآيبان',
        ],
        // الشحن الإلكتروني — CUSTOMER-WALLET §٥. كلُّ عمودٍ يكتبه الخادم؛ والسجلُّ يقول متى تغيّرت
        // حالُ المحاولة ولماذا.
        'payment_intent' => [
            'uuid' => 'المعرّف',
            'gateway' => 'مزوّد الدفع',
            'customer_id' => 'العميل',
            'order_id' => 'الطلبية',
            'order_amount' => 'المدفوع للطلبية',
            'method' => 'طريقة الدفع',
            'flow' => 'نوع العملية',
            'net_amount' => 'المبلغ المشحون',
            'fee_rate' => 'نسبة العمولة',
            'fee_payer' => 'العمولة على',
            'gross_amount' => 'المبلغ المخصوم',
            'provider_fee' => 'عمولة المزوّد',
            'our_reference' => 'المرجع',
            'provider_transaction_id' => 'رقم المعاملة عند المزوّد',
            'provider_link_id' => 'رقم رابط الدفع',
            'payment_url' => 'رابط الدفع',
            'otp_attempts' => 'محاولات رمز التحقق',
            'otp_accepted_at' => 'قُبل رمز التحقق',
            'customer_info' => 'بيانات العميل المرسلة',
            'provider_response' => 'رد المزوّد',
            'failure_reason' => 'سبب الفشل',
            'wallet_entry_id' => 'حركة المحفظة',
            'client_token' => 'رمز الإرسال',
            'expires_at' => 'تنتهي في',
            'succeeded_at' => 'تاريخ النجاح',
            'failed_at' => 'تاريخ الفشل',
        ],
        'online_payment_method' => [
            'gateway' => 'مزوّد الدفع',
            'method' => 'الطريقة',
            'daily_limit' => 'الحد اليومي',
            'monthly_limit' => 'الحد الشهري',
            'yearly_limit' => 'الحد السنوي',
            'updated_by' => 'عدّلها',
        ],
        // ── الصندوق الاستثماري ──────────────────────────────────────────────────────────
        //
        // الفترةُ تُكتب مرّتين في عمرها: يوم تُفتح بما ورثته، ويوم تُقفَل بأرقامها. وكلُّ عمودٍ
        // هنا رقمٌ وُزّع به مالٌ على ناس، فسؤال «من غيّره ومتى» ليس ترفاً.
        'investment_period' => [
            // **ولا `code` ولا `status` هنا.** المشتركُ يسمّيهما، وتجاوزُه بترجمةٍ أخرى يُخرجهما
            // من المشترك كلَّه — فيصير كلُّ جدولٍ بلا `code` مخالفاً، وهو ما يمسكه
            // `AuditAttributeLabelsTest::isSharedColumn()`.
            'starts_on' => 'تبدأ في',
            'ends_on' => 'تنتهي في',
            'subscription_closes_on' => 'يُغلق الاكتتاب في',
            'period_months' => 'مدة الفترة (شهور)',
            'subscription_window_days' => 'نافذة الاكتتاب (أيام)',
            'settlement_months' => 'مدة التسوية (شهور)',
            'capital_lock_months' => 'حبس رأس المال (شهور)',
            'ends_settlement_cycle' => 'تُغلق دورة تسوية',
            'investor_profit_share_percent' => 'نسبة المستثمرين من الربح',
            'opening_stock_cost' => 'البضاعة عند الفتح',
            'opening_cash' => 'النقد عند الفتح',
            'closing_stock_cost' => 'البضاعة عند الإقفال',
            'closing_cash' => 'النقد عند الإقفال',
            'sales_revenue' => 'المبيعات',
            'cost_of_goods_sold' => 'تكلفة المبيعات',
            'cost_damaged' => 'تكلفة الهالك',
            'cost_short' => 'تكلفة العجز',
            'expenses_amount' => 'المصاريف',
            'net_profit' => 'صافي الربح',
            'investors_pool' => 'نصيب المستثمرين',
            'company_share' => 'نصيب الشركة',
            // العلاماتُ المائية: «حتى أين حُسبت» جوابٌ مكتوب لا استنتاجٌ من تواريخ.
            'through_consumption_id' => 'آخر سحب محسوب',
            'through_movement_id' => 'آخر حركة مخزون محسوبة',
            'through_wallet_entry_id' => 'آخر حركة محفظة محسوبة',
            'through_cash_entry_id' => 'آخر حركة خزينة محسوبة',
            'closed_at' => 'تاريخ الإقفال',
            'closed_by' => 'أقفلها',
            'override_reason' => 'سبب التجاوز',
            'overridden_by' => 'من تجاوز',
            'created_by' => 'فتحها',
        ],
        'investment_cash_entry' => [
            'type' => 'نوع الحركة',
            'source_type' => 'نوع المصدر',
            'source_id' => 'رقم المصدر',
            'source_sequence' => 'رقم المحاولة على المصدر',
            'occurred_at' => 'تاريخ الحركة',
            'reverses_entry_id' => 'تعكس الحركة',
        ],
        'investment_unit' => [
            'investor_id' => 'المستثمر',
            'investment_period_id' => 'الفترة',
            'type' => 'نوع الحركة',
            'units' => 'عدد الوحدات',
            'unit_price' => 'سعر الوحدة',
            // ما يجعل «متى يخرج مالي» جواباً لكل دفعةٍ على حدة.
            'locked_until' => 'محبوسة حتى',
            'source_type' => 'نوع المصدر',
            'source_id' => 'رقم المصدر',
            'occurred_at' => 'تاريخ الحركة',
            'reverses_unit_entry_id' => 'تعكس الحركة',
        ],
        'investment_period_share' => [
            'investment_period_id' => 'الفترة',
            'investor_id' => 'المستثمر',
            'units' => 'عدد الوحدات',
            'share_percent' => 'نسبته من الربح',
        ],
        'shortage' => [
            'source' => 'مصدر النقص',
            // **Beside `source`, not instead of it.** That column says who wrote the row down;
            // this says what the shop is out of. A history screen reading «يدوي ← من طلبية» and
            // one reading «حبر ← ورق طباعة» are different corrections.
            'type' => 'نوع النقص',
            'order_item_id' => 'بند الطلبية',
            'customer_id' => 'العميل',
            'product_id' => 'المنتج',
            // The snapshot, not a join — «كيس شحن — ٢٥*٣٥» as it was when the shortage was
            // written. A product renamed since then does not rewrite this row's history.
            'name' => 'الصنف الناقص',
            'required_quantity' => 'الكمية المطلوبة',
            // Both are caches restated from `shortage_supplies` by one action, so a change here
            // is always the consequence of an entry in that ledger rather than somebody typing.
            'supplied_quantity' => 'الكمية التي تم توفيرها',
            'total_paid' => 'إجمالي المدفوع',
            // The same ledger's «منها للمخزن»: bought beyond the shortage, now company stock.
            'surplus_quantity' => 'الكمية الزائدة للمخزن',
            'surplus_value' => 'قيمة الزائد للمخزن',
            'assigned_to_user_id' => 'الموظف المسؤول',
            'created_by_user_id' => 'سجّله',
            'description' => 'الوصف',
        ],
        'design_ticket' => [
            'customer_id' => 'العميل',
            // The snapshot, not a join — «متجر إكس» as it was when the request was written. A
            // customer renamed since then does not rewrite this row's history, and it is also
            // what lets a designer read the ticket without a grant on customers.
            'customer_name' => 'اسم العميل',
            'order_id' => 'الطلبية',
            'designer_pay' => 'أجرة المصمم',
            'title' => 'عنوان الطلب',
            'description' => 'وصف الطلب',
            'instructions' => 'الملاحظات والتعليمات',
            'requested_by_user_id' => 'طلبها',
            // **Two columns and two different facts**, which is why they are named apart here as
            // well: whom the ticket was addressed to, and who actually took it. A reassignment
            // moves the first and must never look as though it moved the second.
            'assigned_designer_id' => 'المصمم المطلوب',
            'accepted_by_user_id' => 'المصمم المستلِم',
            'accepted_at' => 'وقت قبول الطلب',
            'approved_by_user_id' => 'اعتمد التصميم',
            'completed_at' => 'وقت إغلاق التذكرة',
            'approved_customer_design_id' => 'التصميم المعتمد في حساب الزبون',
            'cancellation_reason' => 'سبب الإلغاء',
            'print_colors' => 'ألوان الطباعة المطلوبة',
            // Hidden on the history screen (`AuditHiddenAttributes`), named for the same reason
            // the read markers below are.
            'status_changed_at' => 'وقت آخر تغيير للحالة',
            // Set once, when the system opens the ticket for an order entering «قيد التصميم».
            'opened_automatically' => 'فُتحت تلقائياً',
            // Set once, at creation: the order's status then. Decides whether approval moves it.
            'order_status_at_open' => 'حالة الطلبية عند فتح التذكرة',
            // خارج السجلّ (`DesignTicket::attributesNeverWorthLogging()`)، ومسمّاةٌ لأن الاختبار
            // يسأل عن كلّ عمود — ولأن الاسم الصحيح لا يكلّف شيئاً لو دخلت يوماً.
            'requester_read_message_id' => 'قرأ الطالب حتى الرسالة',
            'designer_read_message_id' => 'قرأ المصمم حتى الرسالة',
        ],
        'design_ticket_file' => [
            'design_ticket_id' => 'التذكرة',
            'kind' => 'نوع الملف',
            'file_kind' => 'صيغة الملف',
            'version' => 'رقم النسخة',
            // The words that make a revision round a conversation rather than a count.
            'review_note' => 'المطلوب تعديله',
            'reviewed_at' => 'وقت المراجعة',
            'reviewed_by' => 'راجعها',
            'uploaded_by_user_id' => 'رفعها',
            'note' => 'ملاحظة المصمم',
            'print_colors' => 'ألوان الطباعة',
        ],
        'design_ticket_file_face' => [
            'design_ticket_file_id' => 'النسخة',
            'position' => 'رقم الصورة',
            'customer_design_id' => 'التصميم في المكتبة',
        ],
        'shortage_supply' => [
            'shortage_id' => 'النقص',
            'treasury_account_id' => 'الحساب',
            'kind' => 'نوع العملية',
            // The part of `quantity` beyond what was missing — shelf stock, not supply.
            'surplus_quantity' => 'منها زائد للمخزن',
            'method' => 'طريقة الدفع',
            'reference' => 'رقم العملية',
            'receipt_disk' => 'قرص الإيصال',
            'receipt_path' => 'مسار الإيصال',
            'receipt_original_filename' => 'اسم ملف الإيصال',
            'receipt_size_bytes' => 'حجم الإيصال',
            'receipt_checksum' => 'بصمة الإيصال',
            // When the goods were got, not when somebody typed it in — `created_at` beside it
            // answers the second question, and the two differ on an entry made the next morning.
            'occurred_on' => 'تاريخ التوفير',
            // `warehouse_id` beside it needs no entry — the shared list above already names it
            // «المخزن», and it means the same thing here as everywhere else.
            'stock_movement_id' => 'الإدخال المخزني',
            'reverses_supply_id' => 'تعكس عملية',
            'recorded_by_user_id' => 'سجّلها',
        ],
        // الحسابات والكاش. `notes`, `is_active`, `amount`, `order_id` and `recorded_by` are named
        // by SHARED.
        'treasury_setting' => [
            'own_account_first' => 'الحساب الشخصي أولاً',
            'block_overdraft' => 'منع الرصيد السالب في العمليات اليدوية',
            'withdrawal_needs_reason' => 'السبب إجباري عند السحب',
            'ask_carrier_fee' => 'سؤال «احتفظ به الناقل» عند التسوية',
            'locked_until' => 'مقفل حتى تاريخ',
            'collect_cash' => 'تجميع النقد عند التسوية',
            'collect_cash_into_id' => 'يُجمع النقد في',
            'collect_bank' => 'تجميع المصارف عند التسوية',
            'collect_bank_into_id' => 'تُجمع المصارف في',
            'collect_wallet' => 'تجميع المحافظ عند التسوية',
            'collect_wallet_into_id' => 'تُجمع المحافظ في',
            'settle_into_settler' => 'التسوية إلى حساب المسوّي',
            'pick_settlement_accounts' => 'اختيار حساب كل نوع عند التسوية',
            'online_fee_payer' => 'عمولة الدفع الإلكتروني على',
            'usd_rate' => 'سعر النظام',
            'auto_salaries' => 'إضافة الرواتب تلقائياً',
            'auto_salaries_from' => 'أول إضافة تلقائية للرواتب',
            'updated_by' => 'عدّلها',
        ],
        'treasury_account' => [
            'name' => 'اسم الحساب',
            'kind' => 'نوع الحساب',
            'holder_user_id' => 'صاحب الحساب',
            'system_code' => 'رمز النظام',
            'settles_into_account_id' => 'تُسوّى إلى',
            'is_collected' => 'يُجمَع عند التسوية',
            'pickup_city_id' => 'كاش مكتب الاستلام',
            'is_default' => 'الحساب الافتراضي لنوعه',
            'currency' => 'العملة',
            'created_by' => 'أنشأه',
        ],
        'treasury_operation' => [
            'type' => 'نوع العملية',
            'from_account_id' => 'من حساب',
            'to_account_id' => 'إلى حساب',
            'category_id' => 'تصنيف المصروف',
            'employee_id' => 'الموظف',
            'system_balance' => 'رصيد النظام',
            'counted_balance' => 'الرصيد المعدود',
            // «صرف عملة» — USD-ACCOUNTS §٣.
            'counter_amount' => 'المبلغ المستلم',
            'rate' => 'سعر الصرف',
            'occurred_at' => 'تاريخ العملية',
            'reverses_operation_id' => 'تعكس عملية',
            'client_token' => 'رمز الإرسال',
            // «تسوية دفعة» — TREASURY-DESIGN §٢٣.
            'order_payment_id' => 'الدفعة',
            // «تصحيح حركة مالية» — TREASURY-DESIGN §٢٦.
            'corrects_movement_id' => 'تصحّح حركة',
        ],
        'treasury_movement' => [
            'account_id' => 'الحساب',
            // An expense out of a dollar account, in dinars at its rate — USD-ACCOUNTS §٨.
            'dinar_amount' => 'المبلغ بالدينار',
            'direction' => 'الاتجاه',
            'kind' => 'نوع الحركة',
            'occurred_at' => 'تاريخ الحركة',
            'source_type' => 'مصدر الحركة',
            'source_id' => 'رقم المصدر',
            'operation_id' => 'العملية',
            'counterpart_account_id' => 'الحساب المقابل',
            'reverses_movement_id' => 'تعكس حركة',
            'revision' => 'رقم إعادة الترحيل',
        ],
        'vendor_payment' => [
            'purchase_order_id' => 'أمر الشراء',
            'currency' => 'العملة',
            'type' => 'نوع الحركة',
            'method' => 'طريقة الدفع',
            'treasury_account_id' => 'الحساب',
            'reference' => 'المرجع',
            'receipt_disk' => 'قرص الإيصال',
            'receipt_path' => 'مسار الإيصال',
            'receipt_original_filename' => 'اسم ملف الإيصال',
            'receipt_size_bytes' => 'حجم الإيصال',
            'receipt_checksum' => 'بصمة الإيصال',
            'paid_at' => 'تاريخ الدفع',
            'reverses_payment_id' => 'تعكس دفعة',
            'purchase_order_return_id' => 'المرتجع',
            'client_token' => 'رمز الإرسال',
        ],
        'treasury_expense_category' => [
            'name' => 'اسم التصنيف',
            'requires_employee' => 'يتطلب موظفاً',
            // Expense or income — TREASURY-DESIGN §٢٦.
            'kind' => 'نوع التصنيف',
        ],

        // The home screen's banners. `sort_order` and `is_active` are absent because SHARED
        // already names them — the whole point of that list.
        'billboard' => [
            'title' => 'عنوان اللوحة',
            'product_id' => 'المنتج الذي تفتحه',
            'external_url' => 'الرابط',
            'starts_at' => 'تبدأ في',
            'ends_at' => 'تنتهي في',
            'created_by' => 'أضافها',
        ],

        // The support desk. `status` is in SHARED already.
        'support_ticket' => [
            'subject' => 'موضوع التذكرة',
            'order_id' => 'الطلبية',
            'assigned_to' => 'مُسندة إلى',
            'customer_id' => 'العميل',
            'customer_read_at' => 'قرأها العميل في',
            'staff_read_at' => 'قرأها الموظف في',
            'customer_read_message_id' => 'قرأ العميل حتى الرسالة',
            'staff_read_message_id' => 'قرأ الموظف حتى الرسالة',
            'last_message_at' => 'آخر رسالة',
            'closed_at' => 'أُغلقت في',
            'closed_by' => 'أغلقها',
        ],

        'ticket_message' => [
            'support_ticket_id' => 'التذكرة',
            'body' => 'نص الرسالة',
            'user_id' => 'كتبها الموظف',
            'customer_id' => 'كتبها العميل',
            'attachment_disk' => 'قرص المرفق',
            'attachment_path' => 'مسار المرفق',
            'attachment_filename' => 'اسم المرفق',
            'attachment_mime_type' => 'نوع ملف المرفق',
            'attachment_kind' => 'صنف المرفق',
            'attachment_size_bytes' => 'حجم المرفق',
            'attachment_width_px' => 'عرض الصورة',
            'attachment_height_px' => 'ارتفاع الصورة',
            'client_token' => 'رمز الإرسال',
        ],

        // التذاكر الداخلية بين الموظفين. `status` و`code` و`is_active` و`sort_order` و`order_id`
        // وأخواتها في SHARED أو بلا حاجة إلى تكرار — ما يطلبه AuditAttributeLabelsTest وحده هنا.
        'internal_ticket' => [
            'title' => 'عنوان التذكرة',
            'priority' => 'الأولوية',
            'category_id' => 'نوع المشكلة',
            'opened_by' => 'صاحب التذكرة',
            'assignee_id' => 'موجّهة إلى',
            'customer_id' => 'العميل',
            'opener_read_message_id' => 'قرأ صاحبها حتى الرسالة',
            'assignee_read_message_id' => 'قرأ الزميل حتى الرسالة',
            'opener_seen_message_id' => 'علّمها صاحبها مقروءة حتى الرسالة',
            'assignee_seen_message_id' => 'علّمها الزميل مقروءة حتى الرسالة',
            'last_message_at' => 'آخر رسالة',
            'closed_at' => 'أُغلقت في',
            'closed_by' => 'أغلقها',
            'last_reminder_at' => 'آخر تذكير',
            'reminder_count' => 'عدد التذكيرات',
        ],

        'internal_ticket_message' => [
            'internal_ticket_id' => 'التذكرة',
            'user_id' => 'كتبها',
            'body' => 'نص الرسالة',
            'reply_to_message_id' => 'ردّاً على الرسالة',
            'client_token' => 'رمز الإرسال',
            'edited_at' => 'عُدّلت في',
            'original_body' => 'النص الأول',
            'retracted_at' => 'حُذفت في',
        ],

        'internal_ticket_attachment' => [
            'message_id' => 'الرسالة',
            'kind' => 'صنف المرفق',
            'filename' => 'اسم المرفق',
            'duration_seconds' => 'مدة الرسالة الصوتية (ثوانٍ)',
            'waveform' => 'موجة الصوت',
        ],

        // محادثة تذكرة التصميم — على شكل التذاكر الداخلية، وبأسمائها (DESIGN-TICKET-CHAT).
        'design_ticket_message' => [
            'design_ticket_id' => 'التذكرة',
            'user_id' => 'كتبها',
            'body' => 'نص الرسالة',
            'reply_to_message_id' => 'ردّاً على الرسالة',
            'client_token' => 'رمز الإرسال',
            'edited_at' => 'عُدّلت في',
            'original_body' => 'النص الأول',
            'retracted_at' => 'حُذفت في',
        ],

        'design_ticket_message_attachment' => [
            'message_id' => 'الرسالة',
            'kind' => 'صنف المرفق',
            'filename' => 'اسم المرفق',
            'duration_seconds' => 'مدة الرسالة الصوتية (ثوانٍ)',
            'waveform' => 'موجة الصوت',
        ],

        'internal_ticket_category' => [
            'name' => 'اسم النوع',
        ],

        'company_setting' => [
            'investor_profit_share_percent' => 'نسبة المستثمرين من الربح (الافتراضية)',
            'instant_order_late_hours' => 'الطلب الفوري «متأخر» بعد (ساعة)',
            // المددُ الأربع. تُنسَخ على صفّ الفترة يوم تُفتح ولا تُقرأ من هنا بعدها — فتغييرُها
            // لا يمسّ فترةً قائمة، وسجلُّ من غيّرها هو ما يفسّر اختلافَ فترتين متجاورتين.
            'investment_period_months' => 'مدة الفترة (شهور)',
            'investment_subscription_window_days' => 'نافذة الاكتتاب (أيام)',
            'investment_settlement_months' => 'مدة التسوية (شهور)',
            'investment_capital_lock_months' => 'حبس رأس المال (شهور)',
            // افتراضُ الشاشة لا قاعدةُ حساب: يُملأ به المربعُ يوم التمويل ثم يُجمَّد المكتوبُ
            // على سطر التوريد، فتغييرُه لا يمسّ رفّاً مُوِّل.
            'default_plain_sale_price' => 'سعر السادة الافتراضي (للكيلو)',
            // The admin's wording of the four customer messages; empty means the built-in text.
            'ready_pickup_message' => 'رسالة الجاهزية — استلام مكتب',
            'ready_delivery_message' => 'رسالة الجاهزية — توصيل',
            'return_courier_message' => 'رسالة الراجع — راجع لدى المندوب',
            'return_carrier_message' => 'رسالة الراجع — راجع لدى شركة التوصيل',
            'vendor_request_message' => 'رسالة المورد — طلبيات التصنيع',
            'courier_contact_message' => 'رسالة المندوب — رقم المندوب للزبون',
            // «إعدادات المتابعة» — CUSTOMER-FOLLOWUP-PLAN.md §3.
            'followup_daily_quota' => 'المتابعة — عدد المنقطعين يومياً لكل موظف',
            'followup_lapsed_days' => 'المتابعة — منقطع بعد (يوم بلا طلبية)',
            'followup_delivered_after_days' => 'المتابعة — بعد الاستلام بـ (يوم)',
            'followup_lapsed_cooldown_days' => 'المتابعة — لا تواصل مع منقطع قبل (يوم)',
            'followup_not_interested_cooldown_days' => 'المتابعة — بعد «غير مهتم» لا تواصل قبل (يوم)',
            'followup_delivered_cooldown_days' => 'المتابعة — لا متابعة استلام بعد تواصل قبل (يوم)',
            'followup_no_answer_tries' => 'المتابعة — محاولات «لم يرد» قبل الإغلاق',
            'followup_owner_days' => 'المتابعة — يبقى العميل مع موظفه (يوم)',
            'followup_off_days' => 'المتابعة — أيام العطلة',
            'followup_order_window_days' => 'المتابعة — تُحسب الطلبية بعد التواصل خلال (يوم)',
            'followup_lapsed_message' => 'رسالة المتابعة — عميل منقطع',
            'followup_delivered_message' => 'رسالة المتابعة — بعد الاستلام',
            'followup_callback_message' => 'رسالة المتابعة — موعد متفق عليه',
            'updated_by' => 'عدّلها',
        ],
        // Only ever an announcement. Notifications as a class are outside the audit trail — see
        // the model — but «اجتماع الساعة ٤» is a deliberate act performed under somebody's name,
        // and the one row that has to outlive the retention prune.
        'notification' => [
            'type' => 'نوع الإشعار',
            'subject_type' => 'نوع السجل',
            'subject_id' => 'رقم السجل',
            'payload' => 'محتوى الإشعار',
            'dedupe_key' => 'مفتاح منع التكرار',
            'causer_id' => 'أرسله',
        ],
        'notification_preference' => [
            'user_id' => 'الموظف',
            'type' => 'نوع الإشعار',
            'scope' => 'الحالة',
            'push' => 'إشعار على الهاتف',
        ],
    ];

    /**
     * Every label this kind of record has.
     *
     * @return array<string, string>
     */
    public static function for(AuditSubject $subject): array
    {
        return array_merge(self::SHARED, self::PER_SUBJECT[$subject->value] ?? []);
    }

    /**
     * Just the labels for the columns in one entry.
     *
     * Narrowed rather than sent whole: a history page carries fifteen entries, and shipping the
     * order dictionary's forty entries with each of them would be most of the response.
     *
     * @param  list<string>  $attributes
     * @return array<string, string>
     */
    public static function forAttributes(?AuditSubject $subject, array $attributes): array
    {
        if ($subject === null || $attributes === []) {
            return [];
        }

        return array_intersect_key(self::for($subject), array_flip($attributes));
    }
}
