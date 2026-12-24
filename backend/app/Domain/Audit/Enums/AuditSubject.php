<?php

declare(strict_types=1);

namespace App\Domain\Audit\Enums;

use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Carrier\Models\NawrisSettlementImport;
use App\Domain\Carrier\Models\NawrisSettlementImportItem;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Catalog\Models\ProductImage;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Comment\Models\Comment;
use App\Domain\Customer\Models\BusinessField;
use App\Domain\Customer\Models\Customer;
use App\Domain\Customer\Models\CustomerDesign;
use App\Domain\Customer\Models\CustomerShop;
use App\Domain\Customer\Models\CustomerSocialLink;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use App\Domain\Delivery\Models\ShippingCompany;
use App\Domain\DesignTicket\Models\DesignTicket;
use App\Domain\DesignTicket\Models\DesignTicketFile;
use App\Domain\DesignTicket\Models\DesignTicketFileFace;
use App\Domain\DesignTicket\Models\DesignTicketMessage;
use App\Domain\DesignTicket\Models\DesignTicketMessageAttachment;
use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Identity\Models\EmployeeServicePrice;
use App\Domain\Identity\Models\Role;
use App\Domain\Identity\Models\User;
use App\Domain\InternalTicket\Models\InternalTicket;
use App\Domain\InternalTicket\Models\InternalTicketAttachment;
use App\Domain\InternalTicket\Models\InternalTicketCategory;
use App\Domain\InternalTicket\Models\InternalTicketMessage;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockBatchConsumption;
use App\Domain\Inventory\Models\StockBatchRevaluation;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\StockItemGroup;
use App\Domain\Inventory\Models\StockMovement;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Inventory\Models\WarehouseStock;
use App\Domain\Investor\Models\FundExpenseCharge;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\InvestmentPeriod;
use App\Domain\Investor\Models\InvestmentPeriodShare;
use App\Domain\Investor\Models\InvestmentUnit;
use App\Domain\Investor\Models\Investor;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealExpense;
use App\Domain\Investor\Models\InvestorDealItem;
use App\Domain\Investor\Models\InvestorDealShare;
use App\Domain\Investor\Models\InvestorDealSupply;
use App\Domain\Investor\Models\InvestorWalletEntry;
use App\Domain\Marketing\Models\Billboard;
use App\Domain\Notification\Models\Notification;
use App\Domain\Notification\Models\NotificationPreference;
use App\Domain\OnlinePayment\Models\OnlinePaymentMethod;
use App\Domain\OnlinePayment\Models\PaymentIntent;
use App\Domain\Order\Models\InstantPriceAcknowledgement;
use App\Domain\Order\Models\InstantPriceRevision;
use App\Domain\Order\Models\ManufacturingCostRate;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Order\Models\OrderDesign;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderLineEdit;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\OrderStatusTransition;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderAdditionalCost;
use App\Domain\PurchaseOrder\Models\PurchaseOrderCostRefund;
use App\Domain\PurchaseOrder\Models\PurchaseOrderItem;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturnItem;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\Settings\Models\CompanySetting;
use App\Domain\Shortage\Models\Shortage;
use App\Domain\Shortage\Models\ShortageSupply;
use App\Domain\Support\Models\SupportTicket;
use App\Domain\Support\Models\TicketMessage;
use App\Domain\Treasury\Models\ExpenseCategory;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasuryMovement;
use App\Domain\Treasury\Models\TreasuryOperation;
use App\Domain\Treasury\Models\TreasurySetting;
use App\Domain\Vendor\Models\StockArrival;
use App\Domain\Vendor\Models\StockArrivalItem;
use App\Domain\Vendor\Models\Vendor;
use App\Domain\Wallet\Models\CustomerWalletEntry;
use App\Providers\AppServiceProvider;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\Relation;

/**
 * Every kind of record the audit trail can describe — and the application's morph map.
 *
 * `activity_log.subject_type` is a *published* value: clients read it, and rows written today
 * will still be read years from now. A PHP class name is the wrong thing to publish. It leaks
 * `App\Domain\Catalog\Models\Product` into the API, and the day a model moves between contexts
 * every historical row silently stops resolving. The alias is ours to keep stable.
 *
 * Registered as Laravel's morph map in {@see AppServiceProvider}, so it governs
 * *every* polymorphic column — the audit trail's subject and causer, Sanctum's `tokenable`, and
 * Spatie's `model_has_roles`. That is why adding a case here is not optional bookkeeping:
 * `ModelConventionsTest` fails the build when a domain model is missing one.
 *
 * The map is not enforced (`Relation::morphMap`, not `enforceMorphMap`). An unmapped model
 * keeps working with its class name rather than throwing at runtime — the test is a better
 * place to catch the omission than a 500 in front of a user.
 */
enum AuditSubject: string
{
    // Identity
    case User = 'user';
    case Role = 'role';
    case EmployeeService = 'employee_service';

    // Customers
    case Customer = 'customer';
    case CustomerShop = 'customer_shop';
    case CustomerSocialLink = 'customer_social_link';
    case CustomerDesign = 'customer_design';
    case Comment = 'comment';
    case BusinessField = 'business_field';

    // Catalogue
    case Product = 'product';
    case ProductCategory = 'product_category';
    case ProductVariant = 'product_variant';
    case ProductPriceTier = 'product_price_tier';
    case ProductImage = 'product_image';

    // Orders
    case Order = 'order';
    case OrderBundle = 'order_bundle';
    case PrintSchedule = 'print_schedule';
    case PrintScheduleEntry = 'print_schedule_entry';
    case OrderItem = 'order_item';
    case OrderDesign = 'order_design';
    case OrderStatusTransition = 'order_status_transition';
    case OrderLineEdit = 'order_line_edit';
    case OrderPayment = 'order_payment';
    case ManufacturingCostRate = 'manufacturing_cost_rate';
    case ProductionCostEntry = 'production_cost_entry';
    case InstantPriceRevision = 'instant_price_revision';
    case InstantPriceAcknowledgement = 'instant_price_acknowledgement';

    // Delivery map
    case City = 'city';
    case Region = 'region';
    case ShippingCompany = 'shipping_company';

    // The carrier side. `nawris_webhook_event` is deliberately absent: it is not a
    // business record and is exempt from the audit rules entirely — see the model.
    case NawrisParcel = 'nawris_parcel';
    case NawrisParcelOrder = 'nawris_parcel_order';
    case NawrisSettlementImport = 'nawris_settlement_import';
    case NawrisSettlementImportItem = 'nawris_settlement_import_item';
    case NawrisGeographyChange = 'nawris_geography_change';

    // Inventory
    case StockItemGroup = 'stock_item_group';
    case StockItem = 'stock_item';
    case Warehouse = 'warehouse';
    case WarehouseStock = 'warehouse_stock';
    case StockMovement = 'stock_movement';
    case StockBatch = 'stock_batch';
    case StockBatchConsumption = 'stock_batch_consumption';
    case StockBatchRevaluation = 'stock_batch_revaluation';

    // Vendors
    case Vendor = 'vendor';
    case StockArrival = 'stock_arrival';
    case StockArrivalItem = 'stock_arrival_item';

    // Purchase orders
    case PurchaseOrder = 'purchase_order';
    case PurchaseOrderItem = 'purchase_order_item';
    case PurchaseOrderAdditionalCost = 'purchase_order_additional_cost';
    case PurchaseOrderCostRefund = 'purchase_order_cost_refund';
    case PurchaseOrderReturn = 'purchase_order_return';
    case PurchaseOrderReturnItem = 'purchase_order_return_item';

    // Investors
    case Investor = 'investor';
    case InvestorDeal = 'investor_deal';
    case InvestorDealItem = 'investor_deal_item';
    case InvestorDealShare = 'investor_deal_share';
    case InvestorDealSupply = 'investor_deal_supply';
    case InvestorDealExpense = 'investor_deal_expense';
    case FundExpenseCharge = 'fund_expense_charge';
    case InvestorWalletEntry = 'investor_wallet_entry';
    case InvestmentPeriod = 'investment_period';
    case InvestmentCashEntry = 'investment_cash_entry';
    case InvestmentUnit = 'investment_unit';
    case InvestmentPeriodShare = 'investment_period_share';

    // Shortages
    case Shortage = 'shortage';
    case ShortageSupply = 'shortage_supply';

    // Design tickets. **Both halves, and the file is the one that matters**: «من رفع النسخة
    // الثالثة؟» and «متى طلب التعديل؟» are the questions the ticket's history exists to answer,
    // and neither of them lives on the ticket row.
    case DesignTicket = 'design_ticket';
    case DesignTicketFile = 'design_ticket_file';
    // The second and later images of a version — DESIGN-VERSION-IMAGES.md.
    case DesignTicketFileFace = 'design_ticket_file_face';
    // محادثة التذكرة، على شكل التذاكر الداخلية — DESIGN-TICKET-CHAT.
    case DesignTicketMessage = 'design_ticket_message';
    case DesignTicketMessageAttachment = 'design_ticket_message_attachment';

    // What the shop shows its customers
    case Billboard = 'billboard';

    // What the customer says to the shop
    case SupportTicket = 'support_ticket';
    case TicketMessage = 'ticket_message';

    // What staff say to each other — INTERNAL-TICKETS-DESIGN. The message and its file are both
    // here for the reason the design ticket's file is: «من قال هذا، ومتى عدّله؟» lives on them.
    case InternalTicket = 'internal_ticket';
    case InternalTicketMessage = 'internal_ticket_message';
    case InternalTicketAttachment = 'internal_ticket_attachment';
    case InternalTicketCategory = 'internal_ticket_category';

    // Company-wide settings
    case CompanySetting = 'company_setting';

    // **Only announcements ever appear here.** Notifications are exempt from the audit trail as
    // a class — they are system consequences, and a log row recording that a log row arrived is
    // the recursion `ActivityLog` itself is excluded to avoid. An announcement is the one that
    // is not: a person wrote it, it landed on every employee's phone, and it cannot be recalled,
    // so «من أرسل هذا؟» has to have an answer that outlives the retention prune.
    //
    // The alias exists so that row publishes `notification` rather than a PHP class name, the
    // same bargain every other case here makes.
    case Notification = 'notification';

    // An employee's push switch, set by an administrator — Docs/notifications/PUSH-PREFERENCES.md.
    case NotificationPreference = 'notification_preference';

    // الحسابات والكاش. The movement is the one `source_type` names back — a treasury operation
    // is itself the source of the movements it writes, under this same alias.
    case TreasuryAccount = 'treasury_account';
    case TreasuryOperation = 'treasury_operation';
    case TreasuryMovement = 'treasury_movement';
    case ExpenseCategory = 'treasury_expense_category';
    case VendorPayment = 'vendor_payment';
    case TreasurySetting = 'treasury_setting';

    // «محفظة الزبون» — Docs/payments/CUSTOMER-WALLET.md.
    case CustomerWalletEntry = 'customer_wallet_entry';

    // «محفظة الموظف» — EMPLOYEE-WALLET-DESIGN.
    case EmployeeWalletEntry = 'employee_wallet_entry';
    case EmployeeWithdrawalRequest = 'employee_withdrawal_request';
    case EmployeeBankAccount = 'employee_bank_account';

    // الشحن الإلكتروني — CUSTOMER-WALLET §٥. `gateway_webhook_event` is absent, like Nawris's.
    case PaymentIntent = 'payment_intent';
    case OnlinePaymentMethod = 'online_payment_method';

    // «متابعة العملاء» — CUSTOMER-FOLLOWUP-PLAN.md.
    case CustomerFollowup = 'customer_followup';
    case CustomerFollowupAttempt = 'customer_followup_attempt';

    /**
     * @return class-string<Model>
     */
    public function modelClass(): string
    {
        return match ($this) {
            self::User => User::class,
            self::EmployeeService => EmployeeServicePrice::class,
            self::Role => Role::class,
            self::Customer => Customer::class,
            self::CustomerShop => CustomerShop::class,
            self::CustomerSocialLink => CustomerSocialLink::class,
            self::CustomerDesign => CustomerDesign::class,
            self::Comment => Comment::class,
            self::BusinessField => BusinessField::class,
            self::Product => Product::class,
            self::ProductCategory => ProductCategory::class,
            self::ProductVariant => ProductVariant::class,
            self::ProductPriceTier => ProductPriceTier::class,
            self::ProductImage => ProductImage::class,
            self::Order => Order::class,
            self::OrderBundle => OrderBundle::class,
            self::PrintSchedule => PrintSchedule::class,
            self::PrintScheduleEntry => PrintScheduleEntry::class,
            self::OrderItem => OrderItem::class,
            self::OrderDesign => OrderDesign::class,
            self::OrderStatusTransition => OrderStatusTransition::class,
            self::OrderLineEdit => OrderLineEdit::class,
            self::OrderPayment => OrderPayment::class,
            self::ManufacturingCostRate => ManufacturingCostRate::class,
            self::ProductionCostEntry => ProductionCostEntry::class,
            self::InstantPriceRevision => InstantPriceRevision::class,
            self::InstantPriceAcknowledgement => InstantPriceAcknowledgement::class,
            self::City => City::class,
            self::Region => Region::class,
            self::ShippingCompany => ShippingCompany::class,
            self::NawrisParcel => NawrisParcel::class,
            self::NawrisParcelOrder => NawrisParcelOrder::class,
            self::NawrisSettlementImport => NawrisSettlementImport::class,
            self::NawrisSettlementImportItem => NawrisSettlementImportItem::class,
            self::NawrisGeographyChange => NawrisGeographyChange::class,
            self::StockItemGroup => StockItemGroup::class,
            self::StockItem => StockItem::class,
            self::Warehouse => Warehouse::class,
            self::WarehouseStock => WarehouseStock::class,
            self::StockMovement => StockMovement::class,
            self::StockBatch => StockBatch::class,
            self::StockBatchConsumption => StockBatchConsumption::class,
            self::StockBatchRevaluation => StockBatchRevaluation::class,
            self::Vendor => Vendor::class,
            self::StockArrival => StockArrival::class,
            self::StockArrivalItem => StockArrivalItem::class,
            self::PurchaseOrder => PurchaseOrder::class,
            self::PurchaseOrderItem => PurchaseOrderItem::class,
            self::PurchaseOrderAdditionalCost => PurchaseOrderAdditionalCost::class,
            self::PurchaseOrderCostRefund => PurchaseOrderCostRefund::class,
            self::PurchaseOrderReturn => PurchaseOrderReturn::class,
            self::PurchaseOrderReturnItem => PurchaseOrderReturnItem::class,
            self::Investor => Investor::class,
            self::InvestorDeal => InvestorDeal::class,
            self::InvestmentPeriod => InvestmentPeriod::class,
            self::InvestmentCashEntry => InvestmentCashEntry::class,
            self::InvestmentUnit => InvestmentUnit::class,
            self::InvestmentPeriodShare => InvestmentPeriodShare::class,
            self::InvestorDealItem => InvestorDealItem::class,
            self::InvestorDealShare => InvestorDealShare::class,
            self::InvestorDealSupply => InvestorDealSupply::class,
            self::InvestorDealExpense => InvestorDealExpense::class,
            self::FundExpenseCharge => FundExpenseCharge::class,
            self::InvestorWalletEntry => InvestorWalletEntry::class,
            self::Shortage => Shortage::class,
            self::DesignTicket => DesignTicket::class,
            self::DesignTicketFile => DesignTicketFile::class,
            self::DesignTicketFileFace => DesignTicketFileFace::class,
            self::DesignTicketMessage => DesignTicketMessage::class,
            self::DesignTicketMessageAttachment => DesignTicketMessageAttachment::class,
            self::ShortageSupply => ShortageSupply::class,
            self::Billboard => Billboard::class,
            self::SupportTicket => SupportTicket::class,
            self::TicketMessage => TicketMessage::class,
            self::InternalTicket => InternalTicket::class,
            self::InternalTicketMessage => InternalTicketMessage::class,
            self::InternalTicketAttachment => InternalTicketAttachment::class,
            self::InternalTicketCategory => InternalTicketCategory::class,
            self::CompanySetting => CompanySetting::class,
            self::Notification => Notification::class,
            self::NotificationPreference => NotificationPreference::class,
            self::TreasuryAccount => TreasuryAccount::class,
            self::TreasuryOperation => TreasuryOperation::class,
            self::TreasuryMovement => TreasuryMovement::class,
            self::ExpenseCategory => ExpenseCategory::class,
            self::VendorPayment => VendorPayment::class,
            self::TreasurySetting => TreasurySetting::class,
            self::CustomerWalletEntry => CustomerWalletEntry::class,
            self::EmployeeWalletEntry => EmployeeWalletEntry::class,
            self::EmployeeWithdrawalRequest => EmployeeWithdrawalRequest::class,
            self::EmployeeBankAccount => EmployeeBankAccount::class,
            self::PaymentIntent => PaymentIntent::class,
            self::OnlinePaymentMethod => OnlinePaymentMethod::class,
            self::CustomerFollowup => CustomerFollowup::class,
            self::CustomerFollowupAttempt => CustomerFollowupAttempt::class,
        };
    }

    /**
     * What to call this kind of record in a history screen.
     */
    public function label(): string
    {
        return match ($this) {
            self::User => 'مستخدم',
            self::EmployeeService => 'خدمة موظف',
            self::Role => 'دور',
            self::Customer => 'عميل',
            self::CustomerShop => 'محل عميل',
            self::CustomerSocialLink => 'رابط تواصل',
            self::CustomerDesign => 'تصميم عميل',
            self::Comment => 'ملاحظة',
            self::BusinessField => 'مجال عمل',
            self::Product => 'منتج',
            self::ProductCategory => 'تصنيف منتجات',
            self::ProductVariant => 'مقاس منتج',
            self::ProductPriceTier => 'شريحة سعر',
            self::ProductImage => 'صورة منتج',
            self::Order => 'طلبية',
            self::OrderBundle => 'مجموعة طلبيات',
            self::PrintSchedule => 'جدول طباعة',
            self::PrintScheduleEntry => 'طلبية في جدول الطباعة',
            self::OrderItem => 'بند طلبية',
            self::OrderDesign => 'تصميم طلبية',
            self::OrderStatusTransition => 'انتقال حالة طلبية',
            self::OrderLineEdit => 'تعديل بند طلبية',
            self::OrderPayment => 'دفعة طلبية',
            self::ManufacturingCostRate => 'معدل تكلفة تصنيع',
            self::ProductionCostEntry => 'قيد تكلفة إنتاج',
            self::InstantPriceRevision => 'تحديث سعر بيع فوري',
            self::InstantPriceAcknowledgement => 'اطلاع على سعر بيع فوري',
            self::City => 'مدينة',
            self::Region => 'منطقة',
            self::ShippingCompany => 'شركة توصيل',
            self::NawrisParcel => 'طرد نورس',
            self::NawrisParcelOrder => 'طلبية في طرد نورس',
            self::NawrisSettlementImport => 'دفعة تسوية نورس',
            self::NawrisSettlementImportItem => 'سطر في دفعة تسوية نورس',
            self::NawrisGeographyChange => 'تغيير في جغرافيا نورس',
            self::StockItemGroup => 'تصنيف',
            self::StockItem => 'مادة',
            self::Warehouse => 'مخزن',
            self::WarehouseStock => 'رصيد مخزني',
            self::StockMovement => 'حركة مخزنية',
            self::StockBatch => 'دفعة تكلفة',
            self::StockBatchConsumption => 'سحب من دفعة تكلفة',
            self::StockBatchRevaluation => 'تعديل تكلفة دفعة',
            self::Vendor => 'مورد',
            self::StockArrival => 'توريد',
            self::StockArrivalItem => 'بند توريد',
            self::PurchaseOrder => 'أمر شراء',
            self::PurchaseOrderItem => 'بند أمر شراء',
            self::PurchaseOrderAdditionalCost => 'تكلفة إضافية لأمر شراء',
            self::PurchaseOrderCostRefund => 'استرداد تكلفة أمر شراء',
            self::PurchaseOrderReturn => 'مرتجع أمر شراء',
            self::PurchaseOrderReturnItem => 'بند مرتجع أمر شراء',
            self::Investor => 'مستثمر',
            self::InvestorDeal => 'صفقة استثمار',
            self::InvestmentPeriod => 'فترة استثمار',
            self::InvestmentCashEntry => 'حركة خزينة الصندوق',
            self::InvestmentUnit => 'وحدات استثمار',
            self::InvestmentPeriodShare => 'نصيب في فترة',
            self::InvestorDealItem => 'مادة في صفقة',
            self::InvestorDealShare => 'حصة مستثمر',
            self::InvestorDealSupply => 'إقرار تمويل',
            self::InvestorDealExpense => 'مصروف صفقة',
            self::FundExpenseCharge => 'حصة من مصروف على البضاعة',
            self::InvestorWalletEntry => 'حركة محفظة مستثمر',
            self::Shortage => 'نقص',
            self::DesignTicket => 'تذكرة تصميم',
            self::DesignTicketFile => 'ملف تذكرة تصميم',
            self::DesignTicketFileFace => 'صورة من نسخة تصميم',
            self::DesignTicketMessage => 'رسالة تذكرة تصميم',
            self::DesignTicketMessageAttachment => 'مرفق رسالة تذكرة تصميم',
            self::ShortageSupply => 'عملية توفير',
            self::Billboard => 'لوحة إعلانات',
            self::SupportTicket => 'تذكرة دعم',
            self::TicketMessage => 'رسالة تذكرة',
            self::InternalTicket => 'تذكرة داخلية',
            self::InternalTicketMessage => 'رسالة تذكرة داخلية',
            self::InternalTicketAttachment => 'مرفق تذكرة داخلية',
            self::InternalTicketCategory => 'نوع تذكرة داخلية',
            self::CompanySetting => 'إعدادات الشركة',
            self::Notification => 'إشعار عام',
            self::NotificationPreference => 'إعداد إشعارات موظف',
            self::TreasuryAccount => 'حساب',
            self::TreasuryOperation => 'عملية على الحسابات',
            self::TreasuryMovement => 'حركة حساب',
            self::ExpenseCategory => 'تصنيف مصروف',
            self::VendorPayment => 'دفعة مورد',
            self::TreasurySetting => 'إعدادات المالية',
            self::CustomerWalletEntry => 'حركة محفظة عميل',
            self::EmployeeWalletEntry => 'حركة محفظة موظف',
            self::EmployeeWithdrawalRequest => 'طلب سحب موظف',
            self::EmployeeBankAccount => 'الحساب المصرفي لموظف',
            self::PaymentIntent => 'محاولة دفع إلكتروني',
            self::OnlinePaymentMethod => 'طريقة دفع إلكتروني',
            self::CustomerFollowup => 'مهمة متابعة عميل',
            self::CustomerFollowupAttempt => 'محاولة تواصل مع عميل',
        };
    }

    /**
     * The map Laravel is handed at boot: alias => class.
     *
     * @return array<string, class-string<Model>>
     */
    public static function morphMap(): array
    {
        $map = [];

        foreach (self::cases() as $subject) {
            $map[$subject->value] = $subject->modelClass();
        }

        return $map;
    }

    /**
     * The alias a model is stored under. Reads it from the live morph map rather than from this
     * enum, so a model that somehow escaped registration is reported as whatever the database
     * would actually hold for it.
     */
    public static function aliasFor(Model $model): string
    {
        return $model->getMorphClass();
    }

    /**
     * @return array<int, string>
     */
    public static function values(): array
    {
        return array_map(fn (self $subject) => $subject->value, self::cases());
    }

    /**
     * Whether the given alias is one this application publishes. Used to reject a filter naming
     * a subject type that cannot exist, rather than quietly returning an empty page.
     */
    public static function isKnown(string $alias): bool
    {
        return self::tryFrom($alias) !== null;
    }

    /**
     * Registers the map with Eloquent. Called once, from the service provider.
     */
    public static function register(): void
    {
        Relation::morphMap(self::morphMap());
    }
}
