import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/models/vendor_payment.dart';

/// الحسابات والكاش — TREASURY-DESIGN §١٠.
abstract interface class TreasuryRepository {
  /// الحسابات التي يقرؤها هذا الشخص — كلُّها لمن يحمل `treasury.view`، وما باسمه لغيره.
  Future<Either<Failure, TreasuryAccounts>> accounts({bool activeOnly = false});

  Future<Either<Failure, TreasuryAccountDetail>> account(int id);

  /// سجلّ الحساب، الأحدث أولاً، وكل سطرٍ بالرصيد الذي تركه.
  ///
  /// [filter] يقصره على مال الطلبيات أو المصاريف، و[search] على طلبيةٍ برقمها — فلترُ الخادم
  /// نفسه (`AccountLedger`): يُحسب الرصيد الجاري على السجل كله ثم يُصفّى. و[perPage] لقراءة
  /// سطرٍ واحد: ما كتبه الخادم للتوّ.
  Future<Either<Failure, Paginated<TreasuryMovement>>> movements(
    int accountId, {
    required int page,
    int? perPage,
    MovementFilter filter = MovementFilter.all,
    String? search,
    DateTime? from,
    DateTime? to,
  });

  /// «المصاريف» — مصاريف كل الحسابات، الأحدث أولاً. مجموعُ الفترة المصفّاة كلِّها (لا الصفحة)
  /// في `extraMeta['expenses_total']`، والمعكوسُ خارجه. §٢١.
  Future<Either<Failure, Paginated<TreasuryMovement>>> expenses({
    required int page,
    DateTime? from,
    DateTime? to,
    int? categoryId,
    int? accountId,
    /// التصنيف والحساب والملاحظة والموظف بالاسم، والمبلغ بالتمام — والمجموع يتبعه.
    String? search,
  });

  /// [notes] الفارغة (`''`) تمسح الملاحظات، والغائبة تتركها — `AccountData::hasNotes`.
  Future<Either<Failure, TreasuryAccount>> saveAccount({
    int? id,
    required String name,
    String? kind,
    bool? isDefault,
    bool? isActive,
    int? holderUserId,
    String? notes,
    bool? isCollected,
    int? pickupCityId,
    bool clearPickupCity = false,
    Currency? currency,
  });

  /// الحسابات التي تقبلها الطريقة، والذي سيختاره الخادم. [incoming] كاذبٌ للمال الخارج — ردٌّ
  /// أو دفعةٌ لمورد — فلا يخرج من عهدة.
  ///
  /// [orderId] الطلبية التي المالُ لها: ما دامت تنتظر في مكتب استلام، «تلقائي» خزنةُ ذلك المكتب
  /// (§١٩).
  Future<Either<Failure, AccountOptions>> accountOptions({
    required String method,
    bool incoming = true,
    int? orderId,

    /// [Currency.usd] for a dollar debt paid out: the dollar accounts alone, and no «تلقائي»
    /// (USD-ACCOUNTS.md §٦). Null is dinars.
    Currency? currency,
  });

  /// عمليةٌ يدوية واحدة. ما تحتاجه من حقول يتبع [kind] — انظر `StoreTreasuryOperationRequest`.
  ///
  /// [clientToken] مفتاحٌ يولَّد مرةً لكل نموذج ويُعاد مع كل محاولة: إن وصل الطلب الأول وانقطع
  /// الرد، أعاد الخادم العمليةَ نفسها بدل أن يكتبها مرتين.
  ///
  /// [occurredAt] is the day it happened, as `YYYY-MM-DD`; null means now.
  /// [confirmBeforeCount] records an expense dated before the account's latest count, after the
  /// person has read the server's warning about it.
  Future<Either<Failure, TreasuryOperation>> recordOperation({
    required OperationKind kind,
    String? amount,
    int? fromAccountId,
    int? toAccountId,
    int? categoryId,
    int? employeeId,
    String? countedBalance,
    String? notes,
    String? clientToken,
    String? counterAmount,
    String? rate,
    String? occurredAt,
    bool confirmBeforeCount = false,
    int? correctsMovementId,
    // A receivable's opening or count: true says the figure is owed to us («لنا»), false that
    // we owe it («علينا»). Null sends nothing, and the server takes «علينا» (§٢٦).
    bool? owedToUs,
  });

  Future<Either<Failure, TreasuryOperation>> reverseOperation(
    int operationId, {
    required String reason,
  });

  /// التصنيفات المفعّلة لنموذج المصروف، أو كلها لصفحة الإعدادات.
  /// The expense categories — or, with [income], the income ones «تسجيل دين لنا» names.
  Future<Either<Failure, List<ExpenseCategory>>> expenseCategories({
    bool activeOnly = true,
    bool income = false,
  });

  /// «ترتيب الحسابات» — every account id in the order the page lists them (§٢٦).
  Future<Either<Failure, Unit>> reorderAccounts(List<int> accountIds);

  Future<Either<Failure, ExpenseCategory>> saveExpenseCategory({
    int? id,
    required String name,
    bool? requiresEmployee,
    bool? isActive,
    bool? countsInProfit,
  });

  Future<Either<Failure, TreasurySettings>> settings();

  /// المفاتيح الحاضرة وحدها تتغيّر؛ [clearLock] يُرسل `locked_until: null` ليفتح القفل.
  ///
  /// [collectKind] النوعُ الذي يخصّه [collectOn] و[collectIntoId] — «التجميع عند التسوية»؛
  /// و[clearCollectInto] يرسل هدفاً فارغاً فيعود إلى افتراضي النوع. و[settleIntoSettler]
  /// «التسوية إلى حساب المسوّي» (§٢٢). و[pickSettlementAccounts] «اختيار حساب كل نوع عند
  /// التسوية» (§٢٤). و[onlineFeePayer] `customer` أو `shop` — «عمولة الدفع
  /// الإلكتروني على» (CUSTOMER-WALLET §٥). [autoSalaries] is «إضافة الرواتب تلقائياً»
  /// (EMPLOYEE-WALLET-DESIGN §١٤); the server sets its start date.
  Future<Either<Failure, TreasurySettings>> saveSettings({
    bool? ownAccountFirst,
    bool? blockOverdraft,
    bool? withdrawalNeedsReason,
    bool? askCarrierFee,
    String? lockedUntil,
    bool clearLock = false,
    AccountKind? collectKind,
    bool? collectOn,
    int? collectIntoId,
    bool clearCollectInto = false,
    bool? settleIntoSettler,
    bool? pickSettlementAccounts,
    String? onlineFeePayer,
    String? usdRate,
    bool clearUsdRate = false,
    bool? autoSalaries,
  });

  /// أين تُسوّى العهدة؛ [targetId] فارغٌ يعيدها إلى القاعدة المبنيّة.
  Future<Either<Failure, TreasuryAccount>> setSettlesInto({
    required TreasuryAccount custody,
    int? targetId,
  });

  Future<Either<Failure, TreasuryOwnership>> ownership();

  Future<Either<Failure, InventoryValue>> inventoryValue();

  // ── دفعات الموردين ────────────────────────────────────────────────────────────────

  Future<Either<Failure, PurchaseOrderPayments>> purchaseOrderPayments(int purchaseOrderId);

  /// تعود بالصف الذي كتبه الخادم، فيُرقَّع القسم به. [clientToken] كما في [recordOperation].
  Future<Either<Failure, VendorPayment>> payVendor({
    required int vendorId,
    required String amount,
    required String method,
    int? purchaseOrderId,
    int? accountId,
    String? reference,
    String? notes,
    String? clientToken,
  });

  /// Cash from the vendor into a drawer after a return; sent as `type: refund`. Returns the row
  /// the server wrote.
  Future<Either<Failure, VendorPayment>> refundFromVendor({
    required int vendorId,
    required int purchaseOrderId,
    required String amount,
    required String method,
    required int accountId,
    String? reference,
    String? notes,
    String? clientToken,
  });

  /// تعود بصف العكس.
  Future<Either<Failure, VendorPayment>> reverseVendorPayment({
    required int vendorId,
    required int paymentId,
    required String reason,
  });

  /// «الحساب مع المورد» — what is owed to one vendor, and every payment. TREASURY-DESIGN §٢٠.
  Future<Either<Failure, VendorAccount>> vendorAccount(int vendorId);

  /// «يُحسب عليه دين للمورد» — an order from before the treasury that is still owed: its total
  /// goes onto the vendor's «علينا», with what was paid on it since. One way.
  Future<Either<Failure, Unit>> countOldOrderAsDebt(int purchaseOrderId);

  /// «خصم من المورد» — نقصٌ أنقصه المورد مما علينا، بلا حركة مال. يُعيد الصفَّ كما حفظه الخادم،
  /// و[clientToken] يجعل الإعادةَ آمنة كما في الدفعة.
  Future<Either<Failure, VendorPayment>> creditVendor({
    required int vendorId,
    required String amount,
    int? purchaseOrderId,
    String? notes,
    String? clientToken,
  });
}
