/// Every permission the system recognises — the app's whole vocabulary of "may I".
///
/// Open this file and you know, exhaustively, what the app can gate on. That is the point of it
/// existing at all: the alternative is `'products.manage'` typed as a string in ten screens,
/// where a rename is a search and a typo is a silently hidden button.
///
/// **It mirrors the backend's `PermissionName.php`, case for case, using the same case names**
/// so the two files diff by eye. That duplication is real and has no compiler watching it, so
/// `permission_contract_test.dart` reads the PHP file and fails when the two lists drift.
///
/// It lives in `core/`, not in `features/auth/`, so a products screen never imports the auth
/// feature merely to name a string.
///
/// **Adding one is a code change on both sides**, and deliberately so: a permission is only real
/// because something checks for it, so a permission nobody checks is a checkbox that lies.
///
/// The three greps that make this layer knowable:
///
/// ```text
/// lib/core/permissions/app_permission.dart   every permission that exists
/// grep -rn "AppPermission\." lib/            every place the app gates on one
/// grep -rn "Session>().isAdmin" lib/         must match only the two staff-creation gates
/// ```
///
/// The third is the one that matters: anything else matching it is a second permission system
/// starting. It is **not zero**, and that is deliberate — creating a staff account is
/// administrators-only *for now*, and the server enforces it with a gate ability rather than a
/// permission, so that it cannot be ticked onto a role. There is no case here to ask for,
/// because there is no permission. See `Session.isAdmin`; the day it is delegated, a case
/// arrives here and those two call sites become `can(...)`.
enum AppPermission {
  // Access management
  viewUsers('users.view', 'عرض المستخدمين'),
  manageUsers('users.manage', 'إدارة المستخدمين وأدوارهم'),

  /// Seeing what a colleague is paid, and setting it. Its own case rather than part of
  /// [manageUsers], because they are different jobs: whoever assigns roles is not necessarily
  /// whoever agrees wages. The salary section of the employee screen is drawn off this — and
  /// off the server, which simply omits the key for anybody without it.
  manageUserSalaries('users.salary', 'عرض رواتب الموظفين وتعديلها'),
  manageRoles('roles.manage', 'إدارة الأدوار والصلاحيات'),

  // Customers
  viewCustomers('customers.view', 'عرض العملاء'),
  manageCustomers('customers.manage', 'إضافة وتعديل العملاء'),

  // Rewriting or removing a note somebody else wrote about a customer. Its own permission
  // rather than part of `customers.manage`: correcting a phone number is bookkeeping, while
  // editing a colleague's sentence under their name is a claim about what they said. Writing a
  // note and changing your own needs no grant at all — reading the record covers it.
  //
  // **One permission for notes on every kind of record** — a customer, a supplier — because the
  // question it answers is one question. See GENERAL-COMMENTS.md.
  //
  // Nothing in the app gates on this. The server computes «صاحبه أو مشرف» per reader and sends
  // the answer as `can_edit` on each note, so the buttons are drawn from the row rather than
  // from a rule this side re-derives. The case exists because `permission_contract_test`
  // requires the two catalogues to match, and because a role screen has to be able to tick it.
  moderateComments('comments.moderate', 'تعديل وحذف ملاحظات الآخرين'),

  // مجالات العمل — what a customer's shop sells. Reading is granted to every role, because
  // the customer form cannot be filled in without the list; curating the list is the rare job.
  viewBusinessFields('business_fields.view', 'عرض مجالات العمل'),
  manageBusinessFields('business_fields.manage', 'إضافة وتعديل مجالات العمل'),

  // Catalogue
  viewProducts('products.view', 'عرض المنتجات والأسعار'),
  manageProducts('products.manage', 'إضافة وتعديل المنتجات والأسعار'),
  // What the shop pays a vendor for a وسيط size, on the product **and** on the order line.
  // Split from `viewProducts` on purpose: taking an order needs the price the customer pays and
  // nothing else, so the server omits the key entirely for anybody without this — the same
  // arrangement `inventory.view_cost` has with the ledger.
  viewProductCost('products.view_cost', 'عرض سعر تكلفة المنتجات الوسيطة'),
  // Archiving a product nothing refers to, reading «أرشيف المنتجات» and restoring from it — one
  // grant for the three, as on the server. See Docs/products/PRODUCT-ARCHIVE.md.
  archiveProducts('products.archive', 'أرشفة المنتجات واستعادتها'),

  // Delivery map — cities and regions share one pair; a region is never administered by
  // somebody who is not also administering its city.
  viewDeliveryLocations('cities.view', 'عرض مدن ومناطق التوصيل'),
  manageDeliveryLocations('cities.manage', 'إضافة وتعديل مدن ومناطق التوصيل'),

  // Who carries the parcels. Its own pair: agreeing rates with a carrier is not the same job as
  // maintaining the list of neighbourhoods.
  viewShippingCompanies('shipping_companies.view', 'عرض شركات التوصيل'),
  manageShippingCompanies('shipping_companies.manage', 'إضافة وتعديل شركات التوصيل'),

  // Stock. One pair covers warehouses, balances and the ledger, exactly as on the backend:
  // whoever may move stock between two warehouses is administering both. Declared here before
  // any screen reads them, because this enum is the contract with `PermissionName.php` — a case
  // missing on one side is what `permission_contract_test.dart` fails the build for.
  viewInventory('inventory.view', 'عرض المخازن والأرصدة والحركات'),
  manageInventory('inventory.manage', 'إدارة المخازن وتسجيل حركات المخزون'),
  // Correcting what a cost layer is carried at — its own grant on the backend because it moves
  // the book value of the business without a shelf being touched.
  revalueStock('inventory.revalue', 'تعديل تكلفة دفعات المخزون'),
  // Knowing how much is on the shelf and knowing what it was bought for are two levels of
  // trust: the storekeeper counts and does not buy. Gates the cost column on the ledger, the
  // value in its header and the cost layers tab — the app decides by checking this, never by
  // the absence of a key in the payload.
  viewStockCost('inventory.view_cost', 'عرض تكلفة المخزون'),

  // Who we buy from. Its own pair rather than folded into inventory.*, the same split
  // `customers.*` draws from `products.*`: agreeing terms with a supplier and receiving what
  // they sent are different jobs. **Recording the shipment itself is still `inventory.manage`** —
  // it writes to the ledger, and that is squarely the storekeeper's work.
  viewVendors('vendors.view', 'عرض الموردين'),
  manageVendors('vendors.manage', 'إضافة وتعديل الموردين'),

  // Purchase orders. Its own pair rather than folded into vendors.*: agreeing terms with a
  // supplier and raising the paperwork against them are different jobs. **Receiving a shipment
  // is neither** — it posts stock, so it is guarded by `inventory.manage` even when it happens
  // on a purchase order's own screen.
  viewPurchaseOrders('purchase_orders.view', 'عرض أوامر الشراء'),
  managePurchaseOrders(
    'purchase_orders.manage',
    'إنشاء وتعديل أوامر الشراء وإرسالها وإلغاؤها',
  ),
  // Undoing a receipt is `inventory.manage` like posting one — this is not the grant that opens
  // that door. It waives the **clock** and nothing else: a receipt nobody can still walk over
  // and verify is a different level of trust, the same reasoning `inventory.revalue` carries.
  // So it is listed here for the permissions screen to grant, and no button is gated on it —
  // the server folds it into `can_reverse_receipt` for the caller who is asking.
  reverseReceiptAnyTime(
    'purchase_orders.reverse_receipt_any_time',
    'التراجع عن استلام شحنة بعد انتهاء مهلة الـ٢٤ ساعة',
  ),

  // Handing received goods back to the vendor: it takes stock off the shelf and moves money, so
  // it is its own grant rather than part of `purchase_orders.manage`.
  returnPurchaseOrders('purchase_orders.return', 'إرجاع بضاعة للمورد'),

  // Orders. One permission per status the workflow can move *into*, so the business composes
  // a designer, a printer and a delivery coordinator out of this list without any of those
  // jobs being named in code. The two dispatch statuses share one permission on purpose; the
  // three returns stay separate, because a clerk does choose which one happened.
  viewOrders('orders.view', 'عرض الطلبيات'),
  manageOrders('orders.manage', 'إضافة وتعديل الطلبيات'),
  discountOrders('orders.discount', 'منح خصم على الطلبية'),
  // Its own grant rather than the discount's — `PermissionName.php`'s own reasoning, and worth
  // repeating here: one gives money away and the other asks the customer for more, and a
  // business may reasonably trust a role with exactly one of them.
  addOrderAdditionalCost('orders.additional_cost', 'إضافة تكلفة إضافية على الطلبية'),
  manageOrderDesigns('orders.designs.manage', 'إدارة تصاميم الطلبية واعتمادها'),
  // Changing an order's lines once its stock has left the shelf. Asked on top of `manageOrders`
  // and `moveOrderToReadyToPrint`, never instead of them; held by nobody until a role is given
  // it, so only an administrator edits drawn lines out of the box.
  editDrawnOrderLines(
    'orders.items.edit_after_draw',
    'تعديل بنود الطلبية بعد خروج البضاعة من المخزن',
  ),
  // Managing an order's lines: each line's quantity and stock quantity on any open order. The
  // server describes every field and every lock (`manage_lines` on the order); the key is the
  // old full edit's, kept so existing role grants keep working. Held by nobody until a role is
  // given it.
  editOrdersFully('orders.edit_fully', 'إدارة بنود الطلبية'),
  // «طلبية تعويض» — goods sent out for free. Its own grant, not the discount's: this gives the
  // goods away and books them as a loss. Held by nobody until a role is given it.
  compensationOrders('orders.compensation', 'إنشاء طلبية تعويض (بضاعة بلا مقابل)'),
  // «أجرة التصميم» — what the customer pays for the design: read and set from the order. Held
  // by nobody until a role is given it. Docs/orders/ORDER-DESIGN-FEE.md.
  setOrderDesignFee('orders.design_fee', 'رؤية وتحديد أجرة التصميم على الطلبية'),

  // «هل أُبلِغ الزبون أنّ طلبه جاهز؟» — the tick an employee puts on an order to say they told
  // the customer, and the box on the home screen counting the orders nobody has told yet.
  //
  // **Its own grant rather than a ride on `manageOrders`**, and the box is the reason: this is
  // one person's morning work, and a queue put in front of the whole shop is a number everybody
  // learns to scroll past. It gates two things — the switch on the order screen, which is drawn
  // for every reader and enabled only for a holder, and the box, which is not drawn at all
  // without it. See ORDER-READY-MESSAGE.md §٤.
  confirmReadyMessage('orders.ready_message', 'رسائل الزبائن (الجاهزية والراجع)'),
  // The warehouse starting to gather an order's goods — before it hands them over below.
  moveOrderToPreparing(
    'orders.status.preparing',
    'تحويل الطلبية إلى بانتظار التجهيز',
  ),
  // The warehouse's own grant: it weighs the goods, names the shelf they leave from, and hands
  // the order to the press. Separate from the two production grants beside it because a
  // different desk does it — the wording is `PermissionName.php`'s, word for word.
  moveOrderToReadyToPrint(
    'orders.status.ready_to_print',
    'تحويل الطلبية إلى جاهزة للطباعة',
  ),
  moveOrderToDesigning(
    'orders.status.designing',
    'تحويل الطلبية إلى قيد التصميم',
  ),
  moveOrderToPrinting(
    'orders.status.printing',
    'تحويل الطلبية إلى قيد الطباعة',
  ),
  // The وسيط road's own step: the job has gone out to the vendor. Its own grant rather than the
  // press's, because a different person sends work out than runs the machine.
  moveOrderToManufacturing(
    'orders.status.manufacturing',
    'تحويل الطلبية إلى قيد التصنيع',
  ),
  moveOrderToReady('orders.status.ready', 'تحويل الطلبية إلى جاهزة'),
  moveOrderToShortage('orders.status.shortage', 'تحويل الطلبية إلى نواقص'),
  dispatchOrders(
    'orders.status.dispatch',
    'تسليم الطلبية للتوصيل أو للاستلام من المكتب',
  ),
  moveOrderToAwaitingDeposit(
    'orders.status.awaiting_deposit',
    'تحويل الطلبية إلى انتظار العربون',
  ),
  moveOrderToDepositPaid('orders.status.deposit_paid', 'تحويل الطلبية إلى عربون مدفوع'),
  // Taking an order on without a عربون — a credit decision, so a grant of its own.
  moveOrderToNoDeposit('orders.status.no_deposit', 'تحويل الطلبية إلى بدون عربون'),
  markOrdersDelivered('orders.status.delivered', 'تأكيد استلام العميل للطلبية'),

  /// Recording that the customer took only part of the order — which shrinks the invoice.
  ///
  /// **The app never checks this.** The server withholds the *fields* from anybody lacking it,
  /// so a screen that renders what it is handed is correct either way. It is here because the
  /// roles screen lists every permission by name.
  recordPartialDelivery('orders.partial_delivery', 'تسجيل تسليم جزئي — يُنقص الفاتورة'),
  settleOrders('orders.status.settled', 'تسوية مبلغ الطلبية'),

  /// «تراجع عن التسوية» و«تراجع عن التسليم» (PR #12).
  ///
  /// **التطبيق لا يسألهما**: الخادم يرسل `can_unsettle` و`undo_delivery_to` على الطلبية لمن
  /// يملكهما، والشاشة ترسم ما تُعطى. هما هنا لأن شاشة الأدوار تعرض كل صلاحيةٍ باسمها، ولأن
  /// العقد مع الخادم حالةً بحالة — `permission_contract_test`.
  unsettleOrders('orders.status.unsettle', 'التراجع عن تسوية الطلبية'),
  undoOrderDelivery('orders.status.undo_delivery', 'التراجع عن تسليم الطلبية'),

  /// «تراجع إلى «X»» on any status (ORDER-STATUS-UNDO.md). Granted to nobody; the owner hands it
  /// out. The app does not ask it either: the server sends `undo_status_to` only to its holders.
  undoOrderStatus('orders.status.undo', 'التراجع عن حالة الطلبية خطوةً إلى الوراء'),
  recordCourierReturn(
    'orders.status.returned_courier',
    'تسجيل راجع لدى المندوب',
  ),
  recordCarrierReturn(
    'orders.status.returned_carrier',
    'تسجيل راجع لدى شركة التوصيل',
  ),
  recordOfficeReturn('orders.status.returned_office', 'تسجيل راجع مكتب'),
  resendOrders('orders.status.resend', 'إعادة إرسال طلبية راجعة'),
  cancelOrders('orders.status.cancelled', 'إلغاء الطلبية'),

  // الأرشيف. Three grants and not one, because they answer three different questions — and
  // none of them is [cancelOrders], which is the neighbour they are most likely to be confused
  // with. «إلغاء تام» says the order happened and ended without a delivery; «حذف» says it
  // should never have been written at all, and its undo puts the stock back on the order
  // rather than leaving the shelf alone. See §١ of ORDER-DELETE-AND-ARCHIVE.md.
  //
  // Deleting and restoring are split for the reason `orders.payments.*` splits three ways: the
  // person who may take a wrong entry out of the shop is not automatically the person who may
  // put one back, and restoring is the heavier of the two — it draws stock again, at today's
  // cost. Reading the archive is split off both, because the supervisor who checks what was
  // deleted is auditing rather than deleting.
  deleteOrders('orders.delete', 'حذف الطلبات'),
  restoreOrders('orders.restore', 'استعادة الطلبات المحذوفة'),
  viewOrderArchive('orders.archive.view', 'عرض أرشيف الطلبات'),

  // The money ledger on an order. Three, and the split that matters is the third: money going
  // *out* — refunded to the customer, or an entry cancelled as a mistake — is a different
  // decision from money coming in. Taking a deposit is a receptionist's daily work; putting a
  // hand back into the drawer belongs to whoever answers for it.
  //
  // Viewing is separate from `orders.view`, so the person printing the bags sees the order and
  // not what the customer has paid.
  /// Saying that the عربون actually arrived.
  ///
  /// In «مدفوعات الطلبيات» rather than «حالات الطلبيات», exactly as PHP files it: it is a check
  /// on the books, not a move on the map.
  ///
  /// **Nothing gates on this case.** The server folds the grant *and* the rule that whoever
  /// claimed the deposit may not confirm it into `can_confirm_deposit` on the order, and the
  /// switch reads that — the second half is not a question this app can answer. See
  /// [Order.canConfirmDeposit].
  confirmDepositReceipt('orders.deposit.confirm', 'تأكيد استلام العربون'),
  viewOrderPayments('orders.payments.view', 'عرض دفعات الطلبية'),
  recordOrderPayments('orders.payments.record', 'تسجيل دفعة على الطلبية'),
  reverseOrderPayments('orders.payments.reverse', 'إلغاء دفعة أو ردّ مبلغ'),
  writeOffOrderPayments('orders.payments.write_off', 'شطب فرق مبلغ الطلبية'),

  /// «مراجعة الدفعات». Gates the review queue in «المالية». **The button on a payment does not
  /// gate on it** — the server folds the grant and the rule that whoever recorded an entry may not
  /// review it into `can_review`, and the row reads that. See [OrderPayment.canReview].
  reviewOrderPayments('orders.payments.review', 'مراجعة دفعات الطلبيات'),

  /// «تسوية دفعة» — a payment's money to the account it reached, before the order is settled,
  /// and back. Gates the home shortcut and the page; the buttons on a payment read the server's
  /// `can_settle` / `can_unsettle`. TREASURY-DESIGN §٢٣.
  settleOrderPayments('orders.payments.settle', 'تسوية دفعات الطلبيات'),

  // The carrier integration's own surface, and separate from `shipping_companies.*`: that pair
  // maintains the list of companies, this one hands parcels to one of them and answers for what
  // comes back. Split in two because seeing that a parcel is stuck is not the authority to
  // declare a delivery conflict resolved — `carrier.manage` gates exactly three buttons: lodge,
  // cancel a shipment, resolve a conflict.
  viewCarrierParcels('carrier.view', 'عرض شحنات الناقل'),
  manageCarrierParcels('carrier.manage', 'إدارة شحنات الناقل'),

  // What a unit of production standard-costs at. The rates are applied automatically the moment
  // an order enters printing, so this pair guards only the table that maintains them — the same
  // split `purchase_orders.*` draws between the paperwork and the ledger it feeds.
  viewManufacturingCostRates('manufacturing_cost_rates.view', 'عرض معدلات تكلفة التصنيع'),
  manageManufacturingCostRates('manufacturing_cost_rates.manage', 'إدارة معدلات تكلفة التصنيع'),

  // Read-only, and its own permission for one reason: every figure in it is already visible
  // somewhere else, but this is the screen that puts revenue and cost side by side — which is a
  // different sensitivity from being allowed to see either alone.
  viewProfitAndLossReport('reports.pnl.view', 'عرض تقرير الأرباح والخسائر'),

  // إحصائيات المبيعات. Separate from the one above, and not a ride on `orders.view` either:
  // the board shows what was sold and how much of it left the warehouse, with no cost and no
  // margin anywhere on it — so it can be handed to the press and the storekeeper, whose own
  // work it reports, without handing them the profit screen. Reusing `reports.pnl.view` here
  // would quietly undo that.
  viewSalesStatisticsReport('reports.sales.view', 'عرض إحصائيات المبيعات'),

  // Investors. Reading and administering are the usual pair; the three money verbs are split
  // off it for the reason `orders.payments.*` splits three ways — recording a deposit, paying an
  // investor out and undoing either are different levels of trust, and whoever edits a deal's
  // name is not necessarily whoever hands over cash.
  viewInvestors('investors.view', 'عرض المستثمرين وصفقاتهم'),
  manageInvestors('investors.manage', 'إضافة وتعديل المستثمرين والصفقات'),
  recordInvestorMoney('investors.money.record', 'تسجيل إيداع أو تمويل أو سحب لمستثمر'),
  reverseInvestorMoney('investors.money.reverse', 'عكس حركة مالية لمستثمر'),
  recordDealExpenses('investor_deals.expenses.record', 'تسجيل مصاريف الصفقة'),

  /// An investor's own account, and nothing else in the system.
  ///
  /// Held by the «مستثمر» role and by no employee. **An investor must never be granted
  /// `orders.view`**: the order resource publishes `total_cogs` and `gross_profit` to anyone who
  /// holds it, on the list endpoint as well as the detail one, so that single grant would show
  /// him every customer's margin.
  viewInvestorPortal('investor_portal.view', 'بوابة المستثمر — رأس ماله وأرباحه وحدها'),

  // النواقص. The usual view/manage pair, and three verbs split off it because they are
  // different levels of trust — the same split `orders.payments.*` draws.
  //
  // **`shortages.assign` is separate from `shortages.manage`**: routing work and doing it are
  // different jobs. A supervisor hands a shortage to somebody without being trusted to spend
  // money on it, and whoever writes shortages down all day should not thereby be able to move
  // other people's queues.
  //
  // **And recording a supply is split from reversing one**: recording is a purchase at a
  // counter, reversing is an admission that one was entered wrongly — and it restates a total
  // somebody may already have reported.
  //
  // There is deliberately no grant for «مكتمل»: that status is written by arithmetic rather
  // than chosen, so no permission reaches it. See `ShortageStatus.php`.
  viewShortages('shortages.view', 'عرض النواقص'),
  manageShortages('shortages.manage', 'إضافة وتعديل النواقص وتغيير حالتها'),
  assignShortages('shortages.assign', 'إسناد النواقص إلى الموظفين'),
  recordShortageSupplies('shortages.supplies.record', 'تسجيل عملية توفير'),
  reverseShortageSupplies('shortages.supplies.reverse', 'عكس عملية توفير'),

  // تذاكر التصميم. Eight, and the splits mirror the server's exactly — see `PermissionName`.
  //
  // **`viewDesignTickets` is narrow on its own**: holding it shows a reader the tickets they
  // raised, the ones addressed to them, the ones they took, and the unclaimed pool.
  // `viewAllDesignTickets` is the supervisor's grant, and a colleague's ticket is a 404 without
  // it rather than a 403.
  //
  // **`reviewDesignTickets` is not what draws the review buttons.** Read `DesignTicket.canReview`
  // instead: the server refuses a reviewer who uploaded the version, even an administrator, and
  // that rule cannot be expressed as a permission.
  viewDesignTickets('design_tickets.view', 'عرض تذاكر التصميم الخاصة به'),
  viewAllDesignTickets('design_tickets.view_all', 'عرض كل تذاكر التصميم'),
  manageDesignTickets('design_tickets.manage', 'إنشاء وتعديل طلبات التصميم'),
  assignDesignTickets('design_tickets.assign', 'إسناد تذاكر التصميم إلى المصممين'),
  acceptDesignTickets('design_tickets.accept', 'قبول طلب التصميم'),
  submitDesignTickets('design_tickets.submit', 'رفع تصميم داخل التذكرة'),
  reviewDesignTickets('design_tickets.review', 'الموافقة على التصميم أو طلب تعديل'),
  // Who enters or changes «أجرة المصمم». The ticket screen reads `DesignTicket.canSetPay`
  // instead; only the new-ticket form, which has no ticket yet, asks for the grant itself.
  setDesignTicketPay('design_tickets.set_pay', 'تحديد أجرة المصمم'),

  // الحسابات والكاش — TREASURY-DESIGN §١٠. بلا `treasury.view` يقرأ الشخص الحسابات التي
  // باسمه وحدها؛ والخادم يقرّر ذلك حساباً حساباً.
  viewTreasury('treasury.view', 'عرض الحسابات والكاش'),
  recordTreasuryOperations('treasury.record', 'إيداع وسحب ومصروف وتحويل'),
  adjustTreasuryBalances('treasury.adjust', 'جرد الحسابات'),
  reverseTreasuryOperations('treasury.reverse', 'عكس عملية على الحسابات'),
  manageTreasury('treasury.manage', 'إدارة الحسابات والتصنيفات'),
  // Receivables («الذمم المالية») and correcting money entered in the wrong account —
  // TREASURY-DESIGN §٢٦.
  manageReceivables('treasury.receivables', 'إدارة الذمم المالية وتصحيح الحركات'),

  // «محفظة الزبون» — Docs/payments/CUSTOMER-WALLET.md. الرؤية والشحن والتعديل والعكس أربعُ ثقات؛
  // والدفعُ من المحفظة على طلبيةٍ تحت `orders.payments.record`.
  viewCustomerWallets('customers.wallet.view', 'عرض محافظ العملاء ومعاملاتها'),
  topUpCustomerWallets('customers.wallet.topup', 'شحن محفظة عميل'),
  adjustCustomerWallets('customers.wallet.adjust', 'تعديل رصيد محفظة عميل'),
  reverseCustomerWalletEntries('customers.wallet.reverse', 'عكس حركة على محفظة عميل'),
  // On top of the adjust grant: a debit may leave the wallet negative — CUSTOMER-WALLET §٩.
  takeCustomerWalletsBelowZero('customers.wallet.below_zero', 'خصم من محفظة عميل تحت الصفر'),

  // «محفظة الموظف» — Docs/employees/EMPLOYEE-WALLET-DESIGN.md §٦. ستُّ ثقات: استلامُ مالٍ من موظف،
  // ووعدُه بمال، وصرفُه له ثلاثُ درجاتٍ مختلفة. وقراءةُ الموظف محفظتَه هو بلا صلاحية.
  //
  // **التطبيق لا يسأل `users.wallet.reverse`**: الخادم يرسل `can_reverse` على السطر لمن يملكها، وهي
  // هنا لأن شاشة الأدوار تعرض كل صلاحيةٍ باسمها، ولأن العقد مع الخادم حالةً بحالة.
  viewEmployeeWallets('users.wallet.view', 'عرض محافظ الموظفين ومعاملاتها'),
  depositToEmployeeWallets('users.wallet.deposit', 'إيداع مال استُلم من موظف'),
  creditEmployeeWallets('users.wallet.credit', 'تسجيل مستحق لموظف'),
  withdrawFromEmployeeWallets('users.wallet.withdraw', 'سحب من محفظة موظف'),
  // Paying and refusing what employees ask for — apart from withdrawing directly, §16.
  approveEmployeeWithdrawals(
    'users.wallet.approve_withdrawal',
    'اعتماد طلبات سحب الموظفين ورفضها',
  ),
  adjustEmployeeWallets('users.wallet.adjust', 'تعديل رصيد محفظة موظف'),
  reverseEmployeeWalletEntries('users.wallet.reverse', 'عكس حركة على محفظة موظف'),
  // On top of the adjust or withdraw grant: a debit or an advance may leave the wallet negative —
  // EMPLOYEE-WALLET-DESIGN §١٥.
  takeEmployeeWalletsBelowZero('users.wallet.below_zero', 'خصم وسحب من محفظة موظف تحت الصفر'),

  // الدفع الإلكتروني عبر EzonePay — CUSTOMER-WALLET §٥. تحويلُ Ezone إلى المصرف تحت
  // `treasury.record` كأيّ تحويل.
  viewOnlinePayments('payments.online.view', 'عرض المدفوعات الإلكترونية'),
  reconcileOnlinePayments('payments.online.reconcile', 'إعادة التحقق من دفعة إلكترونية'),
  manageOnlinePaymentMethods('payments.online.manage', 'إدارة طرق الدفع الإلكتروني وحدودها'),

  // دفعات الموردين — قسمةُ `orders.payments.*` نفسها، في الاتجاه الآخر.
  viewVendorPayments('vendors.payments.view', 'عرض دفعات الموردين'),
  recordVendorPayments('vendors.payments.record', 'تسجيل دفعة لمورد'),
  reverseVendorPayments('vendors.payments.reverse', 'عكس دفعة مورد'),

  // The company's editable defaults. Its own pair rather than riding on an existing one:
  // everybody's screens read them and almost nobody should change them.
  viewCompanySettings('settings.view', 'عرض إعدادات الشركة'),
  manageCompanySettings('settings.manage', 'تعديل إعدادات الشركة'),

  // The audit trail. One permission, not a pair: nothing writes to it by hand.
  viewActivityLogs('logs.view', 'عرض سجل النشاطات'),

  // Interrupting every phone in the company at once. Grantable rather than a Gate on purpose,
  // so the business can hand it to a floor manager with one tick on the roles screen and no
  // deploy — which is exactly why the app must gate the compose screen on `can` and never on
  // `isAdmin`. The two agree today only because no role holds this yet.
  broadcastNotifications('notifications.broadcast', 'إرسال إشعار عام لكل الموظفين'),

  // The hoardings the customer app shows on its home screen. **One permission, not a pair**:
  // there is nothing to guard in reading them — the customer app fetches the live ones with no
  // token at all — so the only job is putting one up and taking it down.
  //
  // Added late: the backend grew this when billboards were built for the customer app and the
  // Dart catalogue was never told, which `permission_contract_test` had been failing on ever
  // since.
  manageBillboards('billboards.manage', 'إدارة اللوحات الإعلانية'),

  // The support desk — what customers are asking from their own app.
  //
  // **A view/manage pair rather than one permission**, and the split is the business's: reading
  // the queue is something a whole shift may need («هل يسأل أحد عن الطلبية ١٢٢٠؟»), while
  // answering, assigning and closing is a job. `SupportTicketController` guards them separately
  // and the roles screen composes them however the shop likes.
  viewSupportTickets('support.view', 'عرض تذاكر الدعم'),
  manageSupportTickets('support.manage', 'الرد على تذاكر الدعم وإسنادها وإغلاقها'),

  // «الطلبات الفورية» — a counter sale of plain stock at a branch (INSTANT-ORDERS-PLAN.md §9).
  // Every move is also limited to the branches the employee works at; the server checks it.
  viewInstantOrders('instant_orders.view', 'عرض الطلبات الفورية'),
  createInstantOrders('instant_orders.create', 'إنشاء طلب فوري'),
  updateInstantOrders('instant_orders.update', 'تعديل طلب فوري جديد'),
  cancelInstantOrders('instant_orders.cancel', 'إلغاء طلب فوري جديد'),
  deliverInstantOrders('instant_orders.deliver', 'تسليم طلب فوري (تم الاستلام)'),
  chooseInstantOrderAccount(
    'instant_orders.choose_account',
    'اختيار حساب غير حساب الفرع عند تسليم طلب فوري',
  ),
  deliverBranchPickupOrders('pickup_orders.deliver', 'تسليم طلبات «استلام مكتب» في فروعه فقط'),
  manageBranches('branches.manage', 'إدارة إعدادات الفروع'),

  // «متابعة العملاء» — CUSTOMER-FOLLOWUP-PLAN.md. Holding `work` is what puts an employee on the
  // morning run's lists; reading everyone's work and shaping the numbers are separate trusts.
  workCustomerFollowups('customer_followups.work', 'تنفيذ مهام متابعة العملاء (تظهر له قائمة يومية)'),
  viewAllCustomerFollowups('customer_followups.view_all', 'عرض مهام وسجل متابعة كل الموظفين'),
  manageCustomerFollowups('customer_followups.manage', 'إدارة إعدادات المتابعة وتوزيع المهام'),

  // The products the design preview draws on (photo, real size, print area). Reading them is
  // open to every signed-in member; this one adds, edits, reorders and removes them.
  managePreviewMockups('preview_mockups.manage', 'إدارة أصناف المعاينة'),

  // "Print schedule". Viewing reads the active schedule; managing builds, reorders, closes and
  // rolls it over, and reads the past ones. The route's `print_schedule.read` ability accepts
  // either.
  viewPrintSchedule('print_schedule.view', 'جدول الطباعة — اطلاع'),
  managePrintSchedule('print_schedule.manage', 'جدول الطباعة — إدارة');

  const AppPermission(this.wire, this.label);

  /// Exactly the string the API sends and the route's `can:` middleware names.
  final String wire;

  /// Arabic, for a screen that lists permissions to a person. Never compared against anything.
  final String label;
}
