import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/router/session_extra_codec.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/storage/token_storage.dart';
import 'package:dayaa/core/store_update/store_update_prompt.dart';
import 'package:dayaa/features/access/models/role.dart';
import 'package:dayaa/features/access/presentation/views/add_employee_page.dart';
import 'package:dayaa/features/access/presentation/views/employee_detail_page.dart';
import 'package:dayaa/features/access/presentation/views/employee_form_page.dart';
import 'package:dayaa/features/access/presentation/views/employees_page.dart';
import 'package:dayaa/features/access/presentation/views/role_detail_page.dart';
import 'package:dayaa/features/access/presentation/views/role_form_page.dart';
import 'package:dayaa/features/access/presentation/views/roles_page.dart';
import 'package:dayaa/features/audit/models/audit_subject.dart';
import 'package:dayaa/features/audit/presentation/views/activity_log_page.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/auth/presentation/views/login_page.dart';
import 'package:dayaa/features/branches/branches_page.dart';
import 'package:dayaa/features/business_fields/presentation/views/business_fields_page.dart';
import 'package:dayaa/features/carrier/presentation/views/nawris_geography_page.dart';
import 'package:dayaa/features/carrier/presentation/views/nawris_settlement_imports_page.dart';
import 'package:dayaa/features/carrier/presentation/views/nawris_settlement_page.dart';
import 'package:dayaa/features/cities/models/city.dart';
import 'package:dayaa/features/cities/presentation/views/cities_page.dart';
import 'package:dayaa/features/cities/presentation/views/city_regions_page.dart';
import 'package:dayaa/features/comments/models/comment_subject.dart';
import 'package:dayaa/features/comments/presentation/views/comments_page.dart';
import 'package:dayaa/features/customer_messages/presentation/views/customer_messages_page.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/customers/presentation/views/add_customer_page.dart';
import 'package:dayaa/features/customers/presentation/views/customer_designs_page.dart';
import 'package:dayaa/features/customers/presentation/views/customer_detail_page.dart';
import 'package:dayaa/features/design_tickets/models/design_ticket_for_order.dart';
import 'package:dayaa/features/design_tickets/models/design_tickets_filter.dart';
import 'package:dayaa/features/design_tickets/presentation/views/design_ticket_detail_page.dart';
import 'package:dayaa/features/design_tickets/presentation/views/design_ticket_form_page.dart';
import 'package:dayaa/features/design_tickets/presentation/views/design_ticket_thread_page.dart';
import 'package:dayaa/features/design_tickets/presentation/views/design_tickets_page.dart';
import 'package:dayaa/features/employee_wallet/presentation/views/employee_wallet_page.dart';
import 'package:dayaa/features/employee_wallet/presentation/views/my_wallet_page.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/views/customer_followup_log_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_attempts_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_board_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_reassign_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_settings_page.dart';
import 'package:dayaa/features/followups/presentation/views/followup_workers_page.dart';
import 'package:dayaa/features/followups/presentation/views/followups_page.dart';
import 'package:dayaa/features/home/presentation/views/home_page.dart';
import 'package:dayaa/features/instant_orders/presentation/views/instant_order_page.dart';
import 'package:dayaa/features/internal_tickets/models/internal_ticket_query.dart';
import 'package:dayaa/features/internal_tickets/presentation/views/internal_thread_page.dart';
import 'package:dayaa/features/internal_tickets/presentation/views/internal_tickets_page.dart';
import 'package:dayaa/features/internal_tickets/presentation/views/new_internal_ticket_page.dart';
import 'package:dayaa/features/investment_fund/models/fund_breakdown.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_cash_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_expenses_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_goods_on_order_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_goods_out_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_profit_owed_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_purchase_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/fund_shelf_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/investment_fund_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/investment_partners_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/investment_period_page.dart';
import 'package:dayaa/features/investment_fund/presentation/views/investment_periods_page.dart';
import 'package:dayaa/features/investment_settings/presentation/views/investment_settings_page.dart';
import 'package:dayaa/features/investor_portal/presentation/views/investor_portal_page.dart';
import 'package:dayaa/features/investors/models/profit_sources.dart';
import 'package:dayaa/features/investors/presentation/views/deal_detail_page.dart';
import 'package:dayaa/features/investors/presentation/views/deal_orders_page.dart';
import 'package:dayaa/features/investors/presentation/views/deals_page.dart';
import 'package:dayaa/features/investors/presentation/views/fund_purchase_order_page.dart';
import 'package:dayaa/features/investors/presentation/views/investor_detail_page.dart';
import 'package:dayaa/features/investors/presentation/views/investor_statement_page.dart';
import 'package:dayaa/features/investors/presentation/views/investors_page.dart';
import 'package:dayaa/features/investors/presentation/views/profit_sources_page.dart';
import 'package:dayaa/features/location/presentation/views/pick_location_page.dart';
import 'package:dayaa/features/manufacturing_cost_rates/models/manufacturing_cost_rate.dart';
import 'package:dayaa/features/manufacturing_cost_rates/presentation/views/manufacturing_cost_rate_form_page.dart';
import 'package:dayaa/features/manufacturing_cost_rates/presentation/views/manufacturing_cost_rates_page.dart';
import 'package:dayaa/features/notifications/presentation/views/compose_announcement_page.dart';
import 'package:dayaa/features/notifications/presentation/views/notifications_page.dart';
import 'package:dayaa/features/notifications/presentation/views/push_preferences_page.dart';
import 'package:dayaa/features/online_payments/presentation/views/online_payment_methods_page.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundle_page.dart';
import 'package:dayaa/features/order_bundles/presentation/views/order_bundles_page.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/orders_filter.dart';
import 'package:dayaa/features/orders/presentation/views/archived_orders_page.dart';
import 'package:dayaa/features/orders/presentation/views/filtered_orders_page.dart';
import 'package:dayaa/features/orders/presentation/views/new_order_page.dart';
import 'package:dayaa/features/orders/presentation/views/order_detail_page.dart';
import 'package:dayaa/features/orders/presentation/views/order_edit_page.dart';
import 'package:dayaa/features/orders/presentation/views/order_manage_page.dart';
import 'package:dayaa/features/orders/presentation/views/order_notes_page.dart';
import 'package:dayaa/features/orders/presentation/views/order_payments_page.dart';
import 'package:dayaa/features/orders/presentation/views/order_status_page.dart';
import 'package:dayaa/features/orders/presentation/views/orders_page.dart';
import 'package:dayaa/features/orders/presentation/views/payment_settlement_page.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule_access.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart' show PickSource;
import 'package:dayaa/features/print_schedule/presentation/views/past_print_schedules_page.dart';
import 'package:dayaa/features/print_schedule/presentation/views/print_schedule_page.dart';
import 'package:dayaa/features/print_schedule/presentation/views/print_schedule_pick_page.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/presentation/views/archived_products_page.dart';
import 'package:dayaa/features/products/presentation/views/product_categories_page.dart';
import 'package:dayaa/features/products/presentation/views/product_detail_page.dart';
import 'package:dayaa/features/products/presentation/views/product_form_page.dart';
import 'package:dayaa/features/products/presentation/views/product_images_page.dart';
import 'package:dayaa/features/products/presentation/views/products_page.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_orders_filter.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/filtered_purchase_orders_page.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/purchase_order_detail_page.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/purchase_order_form_page.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/purchase_orders_page.dart';
import 'package:dayaa/features/purchase_orders/presentation/views/return_to_vendor_page.dart';
import 'package:dayaa/features/reports/presentation/views/discounted_orders_page.dart';
import 'package:dayaa/features/reports/presentation/views/profit_and_loss_page.dart';
import 'package:dayaa/features/reports/presentation/views/sales_statistics_page.dart';
import 'package:dayaa/features/root/presentation/views/inventory_tab_page.dart';
import 'package:dayaa/features/root/presentation/views/parties_page.dart';
import 'package:dayaa/features/root/presentation/views/root_page.dart';
import 'package:dayaa/features/settings/presentation/views/settings_page.dart';
import 'package:dayaa/features/shipping_companies/models/shipping_company.dart';
import 'package:dayaa/features/shipping_companies/presentation/views/shipping_companies_page.dart';
import 'package:dayaa/features/shipping_companies/presentation/views/shipping_company_form_page.dart';
import 'package:dayaa/features/shortages/models/shortage.dart';
import 'package:dayaa/features/shortages/models/shortages_filter.dart';
import 'package:dayaa/features/shortages/presentation/views/record_supply_page.dart';
import 'package:dayaa/features/shortages/presentation/views/shortage_detail_page.dart';
import 'package:dayaa/features/shortages/presentation/views/shortage_form_page.dart';
import 'package:dayaa/features/shortages/presentation/views/shortages_page.dart';
import 'package:dayaa/features/splash/presentation/views/splash_page.dart';
import 'package:dayaa/features/stock_item_groups/presentation/views/stock_item_groups_page.dart';
import 'package:dayaa/features/stock_items/presentation/views/stock_item_form_page.dart';
import 'package:dayaa/features/stock_items/presentation/views/stock_items_page.dart';
import 'package:dayaa/features/support/presentation/views/support_tickets_page.dart';
import 'package:dayaa/features/support/presentation/views/ticket_thread_page.dart';
import 'package:dayaa/features/tickets/presentation/views/tickets_page.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/views/bag_preview_page.dart';
import 'package:dayaa/features/tools/presentation/views/preview_mockup_form_page.dart';
import 'package:dayaa/features/tools/presentation/views/preview_mockups_page.dart';
import 'package:dayaa/features/tools/presentation/views/price_calculator_page.dart';
import 'package:dayaa/features/tools/presentation/views/qr_tool_page.dart';
import 'package:dayaa/features/treasury/presentation/views/expense_categories_page.dart';
import 'package:dayaa/features/treasury/presentation/views/treasury_account_order_page.dart';
import 'package:dayaa/features/treasury/presentation/views/treasury_account_page.dart';
import 'package:dayaa/features/treasury/presentation/views/treasury_page.dart';
import 'package:dayaa/features/treasury/presentation/views/treasury_settings_page.dart';
import 'package:dayaa/features/vendors/models/vendor.dart';
import 'package:dayaa/features/vendors/presentation/views/vendor_detail_page.dart';
import 'package:dayaa/features/vendors/presentation/views/vendor_form_page.dart';
import 'package:dayaa/features/vendors/presentation/views/vendors_page.dart';
import 'package:dayaa/features/wallet/presentation/views/customer_wallet_page.dart';
import 'package:dayaa/features/wallet/presentation/views/wallet_transactions_page.dart';
import 'package:dayaa/features/warehouses/models/warehouse.dart';
import 'package:dayaa/features/warehouses/models/warehouse_stock.dart';
import 'package:dayaa/features/warehouses/presentation/views/record_movement_page.dart';
import 'package:dayaa/features/warehouses/presentation/views/stock_movements_page.dart';
import 'package:dayaa/features/warehouses/presentation/views/warehouse_stocks_page.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

/// Route names, as constants.
///
/// `context.push(Routes.cities)` — never a typed-out `'/cities'`. A path string at a call site
/// is a broken link the compiler cannot see, and it will be found by a tester, not by a build.
abstract final class Routes {
  static const String splash = '/splash';
  static const String login = '/login';

  /// [gate] — [splash] أو [login] — ومعه [target] ليُفتح بعده: `/login?from=%2Forders%2F52`.
  ///
  /// **للويب وحده**، حيث يصل الموظف من رابطٍ نسخه أو من تحديثٍ للصفحة، فيعود إلى ما فتحه لا
  /// إلى الرئيسية. على الهاتف لا روابط تُفتح من خارج التطبيق، وما يُنسى عند الخروج يُنسى عمداً —
  /// انظر `SplashSignedOut` في شاشة البداية.
  static String returningTo(String gate, Uri target) {
    final back = target.toString();
    if (back == home || back.isEmpty) return gate;

    return Uri(path: gate, queryParameters: {_returnParameter: back}).toString();
  }

  /// ما يُفتح بعد [splash] أو [login] إن جاء الموظف من رابط، وإلا `null`.
  ///
  /// **مسارٌ داخليٌّ وحده.** `from` نصٌّ في رابطٍ يكتبه أيُّ أحد، و`https://…` أو `//…` فيه كانا
  /// سيُرسلان الموظف بعد دخوله إلى حيث يشاء كاتبُ الرابط. ولا يُعاد إلى البوابتين نفسيهما: رابطٌ
  /// يدور على نفسه.
  static String? returnTarget(Uri location) {
    final from = location.queryParameters[_returnParameter];
    if (from == null || !from.startsWith('/') || from.startsWith('//')) return null;
    if (from.startsWith(splash) || from.startsWith(login)) return null;

    return from;
  }

  static const String _returnParameter = 'from';

  /// The four tabs inside the shell. Each is the first location of its own branch, so
  /// `context.go(Routes.warehouse)` selects that tab rather than covering the shell.
  static const String home = '/';

  /// The investor's whole application.
  ///
  /// **Declared outside the shell**, unlike every tab: reaching [home] builds the bottom
  /// navigation bar and the drawer behind it, which are full of screens an investor must not
  /// have. Conditioning that screen would leave him one bug away from the staff app.
  static const String investorPortal = '/investor';

  /// The staff screens for investors and their deals.
  static const String investors = '/investors';
  static const String investorDeals = '/investor-deals';

  /// لوحةُ الصندوق: قيمتُه وفترتُه.
  static const String investmentFund = '/investment';

  /// سجلُّ الفترات — ما حلّ محلّ «قائمة الصفقات».
  static const String investmentPeriods = '/investment/periods';

  /// شركاءُ الصندوق في فترتين — من يقتسم ربحَ هذه الفترة، ومن يقتسم ربحَ التي تليها.
  static const String investmentPartners = '/investment/partners';

  /// فترةٌ واحدة: طلبياتُها، ونصيبُ كلِّ مستثمرٍ من كلٍّ منها.
  static String investmentPeriod(int id) => '/investment/periods/$id';

  /// الفترةُ مفتوحةً على تبويب «المصاريف» — من بطاقة مصروفٍ في «مصاريف الصندوق».
  static String investmentPeriodExpenses(int id) => '/investment/periods/$id?tab=expenses';

  /// «مصاريف الصندوق» — كلُّها بجانب فتراتها، من بابٍ على اللوحة.
  static const String investmentExpenses = '/investment/expenses';

  /// شراءُ أمرِ شراءٍ بمال الصندوق — ما حلّ محلّ شاشة «تمويل الأمر».
  static const String fundPurchase = '/investment/purchase';

  /// ما وراء كلّ بندٍ في لوحة الصندوق: سجلُّ الخزينة، وموادُّ الرفّ، وطلبياتُ البضاعة الخارجة،
  /// والطلبياتُ التي صنعت الأرباحَ المستحقّة.
  static const String investmentCash = '/investment/cash';
  static const String investmentOnOrder = '/investment/on-order';
  static const String investmentShelf = '/investment/shelf';
  static const String investmentInFlight = '/investment/in-flight';
  static const String investmentReceivables = '/investment/receivables';
  static const String investmentProfitOwed = '/investment/profit-owed';

  /// قواعدُ الصندوق الأربع — خلف `settings.view`.
  static const String investmentSettings = '/investment-settings';

  /// «رسائل الزبائن» — the wording of the ready and return messages. Behind `settings.view`.
  static const String customerMessages = '/customer-messages';

  /// «متابعة العملاء» — today's list. Behind `customer_followups.work`.
  static const String followups = '/followups';

  /// «إعدادات المتابعة». Behind `customer_followups.manage`.
  static const String followupSettings = '/followup-settings';

  /// «لوحة المتابعة». Behind `customer_followups.view_all` or `.manage`.
  static const String followupBoard = '/followup-board';

  /// The attempts behind a board number. Same grants as the board; opened only from it, with a
  /// `FollowupAttemptsFilter` as the payload.
  static const String followupBoardAttempts = '/followup-board/attempts';

  /// «موظفو المتابعة». Same grants as the board.
  static const String followupWorkers = '/followup-workers';

  /// «نقل مهام بين الموظفين», opened from «موظفو المتابعة». Behind `customer_followups.manage`.
  static const String followupReassign = '/followup-workers/reassign';

  /// A colleague's list, from the board. Same grants as the board.
  static const String followupsOfPath = '/followups/team/:id';

  static String followupsOf(int userId) => '/followups/team/$userId';

  /// الحسابات والكاش — اللوحة، وصفحة الحساب الواحد.
  static const String treasury = '/treasury';

  static String treasuryAccount(int id) => '/treasury/accounts/$id';

  /// «إعدادات المالية» — خلف `treasury.manage`.
  static const String treasurySettings = '/treasury/settings';

  /// «ترتيب الحسابات» — behind `treasury.manage`. TREASURY-DESIGN §٢٦.
  static const String treasuryAccountOrder = '/treasury/account-order';

  /// «تصنيفات المصروفات» — كانت قسماً في «إعدادات المالية».
  static const String expenseCategories = '/treasury/expense-categories';

  /// «طلب فوري» — a counter sale on one screen, behind `instant_orders.create`.
  /// INSTANT-ORDERS-PLAN.md §3.
  static const String newInstantOrder = '/instant-orders/new';

  /// Editing a «جديدة» instant order, behind `instant_orders.update`. Opened with the order as
  /// `extra`; a deep link without one goes to the order instead.
  static String editInstantOrder(int orderId) => '/instant-orders/$orderId/edit';

  /// «إعدادات الفروع» — behind `branches.manage`. §8.
  static const String branches = '/branches';

  /// «تسوية الدفعات» — من الرئيسية، خلف `orders.payments.settle`. TREASURY-DESIGN §٢٣.
  static const String paymentSettlement = '/payment-settlement';

  /// «تسوية ملف النورس» — خلف `orders.status.settled`. NAWRIS-SETTLEMENT-IMPORT.md.
  static const String nawrisSettlement = '/nawris-settlement';

  /// The Nawris geography screen, behind `carrier.view`. The notification deep-links here.
  static const String nawrisGeography = '/nawris-geography';

  static const String nawrisSettlementImports = '/nawris-settlement/imports';

  static String nawrisSettlementImport(int id) => '/nawris-settlement/imports/$id';

  static String investor(int id) => '/investors/$id';

  /// Every movement of one investor's money. **Registered before `/investors/:id`** for the
  /// reason [investorDealOrders] gives.
  static String investorStatement(int id) => '/investors/$id/statement';

  /// «من أين جاء هذا الرقم؟» — بوّابةٌ من بطاقة أرباحه. **قبل `/investors/:id`** لما يقوله
  /// [investorDealOrders].
  static String investorProfitSources(int id, ProfitGate gate) =>
      '/investors/$id/profit/${gate.value}';

  static String investorDeal(int id) => '/investor-deals/$id';

  /// The orders that sold one deal's goods.
  ///
  /// **Registered before `/investor-deals/:id`**, or a bare `:id` swallows the segment behind it
  /// and hands «7/orders» to `int.parse`.
  static String investorDealOrders(int id) => '/investor-deals/$id/orders';
  static const String orders = '/orders';

  /// The orders behind one number on the home screen. Takes an [OrdersFilter] as `extra` — the
  /// Arabic title travels with it, because this app deliberately holds no table of status names.
  static const String ordersFiltered = '/orders/filter';

  /// أرشيف الطلبيات — المحذوفة وحدها.
  ///
  /// **يُعلَن قبل `/orders/:id`** كجاره [ordersFiltered]، وإلا قرأ go_router كلمة «archive»
  /// رقمَ طلبية ورماها إلى `int.parse`. نفس الترتيب مفروضٌ على الخادم للسبب نفسه — الربط
  /// الضمني هناك يجيب ٤٠٤ على طلبيةٍ اسمها «archive» — ونفس المسار لِيقرأ من يقرأ الاثنين معاً
  /// أنهما شيءٌ واحد على طرفَي السلك.
  ///
  /// خارج الصدفة: يُدخَل من الدرج، والشريط السفلي يجب ألّا يدّعي أن القارئ على تبويبٍ غادره.
  /// وبلا `extra`: الشاشة تفتح على «الكل» وتُفلتَر من داخلها بنفس ورقة الطلبيات، لأن
  /// [OrdersFilter] لا يستطيع حمل السؤال الذي تطرحه — انظر §٨.
  static const String archivedOrders = '/orders/archive';
  static const String warehouse = '/warehouse';
  static const String customers = '/customers';

  /// Reached from the drawer. Outside the shell, so the bottom bar never claims the user is on
  /// a tab they have left. It held the tab المخزن now has, and they traded places for the plain
  /// reason the workshop gave: the stock is opened every day, the catalogue once in a while.
  static const String products = '/products';

  /// The shelves of one warehouse, and the ledger narrowed to it. Full paths rather than
  /// children of `/warehouse`: the tab's branch keeps the bottom bar under everything nested in
  /// it, and a room of shelves is a place the user goes *to*, not a tab they browse between.
  static String warehouseStocks(int warehouseId) =>
      '/warehouse/$warehouseId/stocks';

  static String warehouseMovements(int warehouseId) =>
      '/warehouse/$warehouseId/movements';

  static const String warehouseStocksPath = '/warehouse/:id/stocks';
  static const String warehouseMovementsPath = '/warehouse/:id/movements';

  /// Every movement in the workshop, whatever the place.
  static const String stockMovements = '/stock-movements';

  /// أصناف المخزون — the shelves themselves: a material at a size, and the only thing a
  /// warehouse now holds a quantity of.
  ///
  /// Flat rather than a child of `/warehouse`, because a shelf is not a warehouse's: two
  /// products at one size draw on one pile, and the same pile is stocked in three rooms. It is
  /// reference data the stock tab points *at*, not a page inside it.
  static const String stockItems = '/stock-items';

  /// Opening a shelf, or correcting one. Takes a `StockItemFormArgs` as `extra` — the shelf
  /// being edited, or the material a new one is filed under.
  ///
  /// Its `GoRoute` is declared **before** [stockItems]'s, and before any future
  /// `/stock-items/:id`, because go_router matches in declaration order and `:id` would read the
  /// literal word «form» as an id. The same trap `/vendors/form` sits beside.
  static const String stockItemForm = '/stock-items/form';

  /// مجموعات الأصناف — the material a shelf is a size of, «كيس شحن» before it has a size.
  ///
  /// A sibling of [stockItems] rather than a parent path with the sizes underneath: a material
  /// holds nothing and is administered on its own, and its sizes arrive inside its own record
  /// rather than from a filtered list — `/stock-items` carries no group filter at all.
  static const String stockItemGroups = '/stock-item-groups';

  /// الأرباح والخسائر. A flat route with no id: the report is about a period the screen itself
  /// chooses, so there is nothing to put in the path.
  static const String profitAndLoss = '/reports/profit-loss';

  /// «الطلبيات المخصومة» — the orders behind the report's discount line. The period rides in
  /// the query, `?from=…&to=…`, because it is the report's and not this screen's to choose.
  static const String profitAndLossDiscounts = '/reports/profit-loss/discounts';

  static String profitAndLossDiscountsFor({required String from, required String to}) =>
      Uri(path: profitAndLossDiscounts, queryParameters: {'from': from, 'to': to}).toString();

  /// إحصائيات المبيعات. A flat route with no id, for the same reason as the one above — and a
  /// sibling of it rather than a tab inside it, because the two answer to different permissions.
  static const String salesStatistics = '/reports/sales-statistics';
  static const String cities = '/cities';

  /// مجالات العمل — the trades a customer's shop can be in.
  static const String businessFields = '/business-fields';

  /// تصنيفات المنتجات — the headings the catalogue is organised under.
  static const String productCategories = '/product-categories';

  /// ما تكلّفه ساعة عمل، وتشغيل الآلة، والمصاريف العامة. A flat pair rather than a nested form,
  /// because a rate is reached from its own list and — one day — from the product it is pinned to.
  static const String manufacturingCostRates = '/manufacturing-cost-rates';
  static const String manufacturingCostRateForm =
      '/manufacturing-cost-rates/form';

  /// Who carries our parcels. A flat pair rather than a nested form, because adding a company
  /// is reached from the list *and* — one day — from the dispatch screen when the carrier
  /// somebody wants is not on it yet.
  static const String shippingCompanies = '/shipping-companies';
  static const String shippingCompanyForm = '/shipping-companies/form';

  /// Who we buy from. The form takes the vendor as `extra`, so it opens filled without a second
  /// request for a record the list already has.
  static const String vendors = '/vendors';
  static const String vendorForm = '/vendors/form';

  /// One supplier. Takes the row as `extra` so the screen opens filled.
  static const String vendorDetailPath = '/vendors/:id';

  static String vendor(int vendorId) => '/vendors/$vendorId';

  // ── النواقص ───────────────────────────────────────────────────────────────
  /// تذاكر التصميم — the design queue.
  static const String designTickets = '/design-tickets';

  /// Raising one. Declared **before** `/design-tickets/:id`, so the literal word «form» is not
  /// read as an id — the trap `/shortages/form` sits beside.
  static const String designTicketForm = '/design-tickets/form';

  /// The list opened on a question somebody else settled — one customer's tickets, say.
  static const String designTicketsFiltered = '/design-tickets/filter';

  static const String designTicketDetailPath = '/design-tickets/:id';

  static String designTicket(int id) => '/design-tickets/$id';

  /// «التذاكر»: تذاكر التصميم وتذاكر العملاء، تبويبين. بابُها الأيقونةُ في الشريط (`TicketsButton`)؛
  /// والمساران القديمان باقيان لمن يصل إليهما من إشعارٍ أو من صفحة عميل.
  static const String tickets = '/tickets';

  /// «الرد داخل التذكرة». A child of the ticket, because that is what it is: the conversation
  /// about *this* request. Still spelt `comments`, the path the notes lived on — the bell's
  /// stored routes point here.
  static const String designTicketCommentsPath = 'comments';

  static String designTicketComments(int id) => '/design-tickets/$id/comments';

  static const String shortages = '/shortages';

  /// Writing one down by hand, or correcting one. Declared **before** `/shortages/:id`, so the
  /// literal word «form» is not read as an id — the same trap `/purchase-orders/form` sits
  /// beside.
  static const String shortageForm = '/shortages/form';

  /// «تسجيل توفير» — a page rather than a sheet, and it answers with a [SupplyEntry]. The نقص it
  /// is about travels as `extra`: the screen prints its name, its remainder and its unit, and
  /// there is nothing to show without one.
  static const String shortageSupply = '/shortages/supply';

  /// The نواقص behind one question — one order's, reached from that order. Takes a
  /// [ShortagesFilter] as `extra`, so the Arabic title travels with the question, exactly as
  /// [purchaseOrdersFiltered] does. Declared **before** `:id`, or «filter» is read as an id.
  static const String shortagesFiltered = '/shortages/filter';

  static const String shortageDetailPath = '/shortages/:id';

  static String shortage(int id) => '/shortages/$id';

  // ── أوامر الشراء ──────────────────────────────────────────────────────────
  static const String purchaseOrders = '/purchase-orders';

  /// The purchase orders behind one number on a supplier's screen. Takes a [PurchaseOrdersFilter]
  /// as `extra`, so the Arabic title travels with the question — the same arrangement
  /// [ordersFiltered] uses.
  static const String purchaseOrdersFiltered = '/purchase-orders/filter';
  /// Writing one line into the stock ledger. A page, not a sheet: the form asks for a kind, a
  /// quantity, a reason, a cost and a note, and a sheet holding pickers of its own left the
  /// fields being typed into under the keyboard.
  static const String recordStockMovement = '/stock-movements/record';

  static const String purchaseOrderForm = '/purchase-orders/form';

  /// Financing one order — the deal born from it, and the only way one is born. Declared
  /// **before** `/purchase-orders/:id`, so `:id` cannot capture the literal word, and carrying
  /// the order as `extra` rather than in the path: the screen needs its lines and its cost, not
  /// only its number.
  static const String purchaseOrderFunding = '/purchase-orders/funding';

  /// Handing one order's goods back to the vendor. Before `/purchase-orders/:id` and carrying the
  /// order as `extra`, for the same two reasons.
  static const String purchaseOrderReturn = '/purchase-orders/return';
  static const String purchaseOrderDetailPath = '/purchase-orders/:id';

  static String purchaseOrder(int id) => '/purchase-orders/$id';

  /// The form, opened from a supplier's own screen.
  ///
  /// The vendor rides in `extra` so the picker opens already answered; the id is in the query
  /// as well, so a link that lost its `extra` — a deep link, a restored back stack — still
  /// knows which supplier it is about.
  static String newVendorPurchaseOrder(int vendorId) =>
      '$purchaseOrderForm?vendor=$vendorId';

  /// The same door, named for what it does — the home screen's «مورد جديد» shortcut points at
  /// it, and «open the form on nothing» reads better as its own name than as a bare path.
  static const String addVendor = vendorForm;

  /// The neighbourhoods inside one city. Declared as a child of `/cities`, because that is what
  /// they are: a region has no life outside its city, and the path saying so matches the API,
  /// where `/cities/{city}/regions/{region}` makes another city's region a 404 by construction.
  static const String cityRegionsPath = ':id/regions';

  static String cityRegions(int cityId) => '/cities/$cityId/regions';

  /// Who works here. Reached from the drawer, and guarded by `users.view`.
  static const String employees = '/employees';

  /// Registering a colleague. Administrators only — see `Session.isAdmin`.
  static const String addEmployee = '/employees/new';

  /// One member of staff — what they are, and everything done to their account.
  static const String employeePath = '/employees/:id';

  static String employee(int id) => '/employees/$id';

  /// Correcting their name, email and phone. Not their password, not their roles and not their
  /// wage: each of those is guarded differently and reached its own way.
  static const String editEmployeePath = '/employees/:id/edit';

  static String editEmployee(int id) => '/employees/$id/edit';

  /// The jobs this business has. A sibling of [employees] rather than a child: a role exists
  /// whether or not anybody holds it, and it is administered by a different permission.
  static const String roles = '/roles';

  /// Creating one. Declared **before** `/roles/:id` below, because GoRouter matches in
  /// declaration order and `:id` would otherwise swallow the word `new`.
  static const String newRole = '/roles/new';

  static const String roleDetailPath = '/roles/:id';

  static String role(int roleId) => '/roles/$roleId';

  /// Editing an existing one — the same screen that creates.
  static const String editRolePath = '/roles/:id/edit';

  static String editRole(int roleId) => '/roles/$roleId/edit';

  /// صندوق الإشعارات. Outside the shell and reached from the bell in the app bar, which is in
  /// *two* shells — the staff one and the investor portal — so this route is the single
  /// destination both of them push.
  /// تذاكر الدعم — the queue of what customers are asking from their own app.
  static const String supportTickets = '/support/tickets';

  /// One thread. **A child of the queue**, so the back button lands on the list rather than on
  /// whatever screen happened to link here.
  static String supportTicket(int id) => '/support/tickets/$id';

  /// التذاكر الداخلية بين الموظفين — **بلا صلاحية**: كلُّ موظفٍ يفتح تذكرةً إلى زميل.
  static const String internalTickets = '/internal-tickets';

  /// القائمةُ مقصورةً على طلبيةٍ أو عميل — والحمولةُ `InternalTicketSubject`.
  static const String internalTicketsFiltered = '/internal-tickets/filter';

  /// «تذكرة جديدة». **قبل `/:id`**، فلا تُقرأ الكلمةُ رقماً. والحمولةُ `InternalTicketSubject?`.
  static const String newInternalTicket = '/internal-tickets/new';

  /// المحادثة. **المسارُ نفسه الذي يرسله الخادم في الإشعار** (`/internal-tickets/{id}`).
  static const String internalTicketPath = '/internal-tickets/:id';

  static String internalTicket(int id) => '/internal-tickets/$id';

  static const String notifications = '/notifications';

  /// Composing an announcement. Nested under the list on purpose: it is reached from there and
  /// nowhere else, and the list is where the sender returns to see it landed.
  static const String composeAnnouncement = '/notifications/compose';

  /// إنشاء رمز QR.
  ///
  /// تحت `/tools` رغم أنه **لا شاشة على `/tools` نفسها**: «الأدوات» قائمةٌ تنفتح تحت زرٍّ في
  /// شريط التطبيق بجانب الجرس — [ToolsMenuButton] — لا صفحةٌ تُفتح لتُفتح منها صفحة ثانية.
  /// المسار يبقى مصنَّفاً لأن الأداة الثانية تقف بجانبه، ولأن المسار الذي يقول أيَّ قسمٍ هذا
  /// يقرأه من يقرأ سجلّاً بعد شهر.
  static const String qrTool = '/tools/qr';

  /// نفس الأداة، تُفتح لتُعيد ملفاً بدل أن تسلّمه لورقة النظام — انظر [QrToolPage.picking].
  ///
  /// مسارٌ ثانٍ لا مُعامل `extra`: النهاية مختلفة لا الشاشة، ومسارٌ يقول ذلك يظهر في السجلّ
  /// ويُفتح في الاختبار بسطر.
  static const String qrToolPick = '/tools/qr/pick';

  /// معاينة التصميم على الكيس.
  ///
  /// تقبل `extra` من نوع [PickedFile] — تصميمٌ تفتح عليه الشاشة حين تُفتح من ملفٍ موجود بدل أن
  /// يُرفع واحدٌ من الصفر. وبلا `extra` تفتح فارغة، وهي حالة الرابط العميق.
  static const String bagPreview = '/tools/bag-preview';

  /// أصناف المعاينة — the list staff manage the preview's products from. Guarded by
  /// `preview_mockups.manage`; anybody else lands on the preview itself.
  static const String previewMockups = '/tools/preview-mockups';

  /// A new preview product. A literal path, registered before [previewMockup]'s `:id`.
  static const String newPreviewMockup = '/tools/preview-mockups/new';

  /// Editing one. Takes the `PreviewMockup` as `extra`; without it (a refresh, a deep link) it
  /// falls back to [previewMockups].
  static String previewMockup(int id) => '/tools/preview-mockups/$id';

  /// حاسبة الأسعار — a customer's list priced by the catalogue, and a message to send back.
  ///
  /// Unlike the two tools beside it there are records behind it — the prices — so it carries
  /// the grant that reads them, `products.view`.
  static const String priceCalculator = '/tools/price-calculator';

  /// Preferences, what this build is, and the way out. Outside the shell: it is a place the
  /// user goes *to*, not a tab they browse between.
  static const String settings = '/settings';

  /// Registering a customer. A path under `/customers` rather than a top-level `/add-customer`,
  /// so the URL says what is being added — and outside the shell, because a form is a task the
  /// user is *in*, not a tab they are browsing.
  static const String addCustomer = '/customers/new';

  /// One customer, everything about them. Declared **after** `/customers/new` below, because
  /// GoRouter matches in declaration order and `:id` would otherwise swallow the word `new`.
  static const String customerDetail = '/customers/:id';

  static String customer(int id) => '/customers/$id';

  /// Editing an existing one. The same screen that registers a customer.
  static const String editCustomerPath = '/customers/:id/edit';

  static String editCustomer(int id) => '/customers/$id/edit';

  /// A customer's artwork.
  static const String customerDesignsPath = '/customers/:id/designs';

  static String customerDesigns(int id) => '/customers/$id/designs';

  /// What staff have written to each other about a customer.
  static const String customerCommentsPath = '/customers/:id/comments';

  static String customerComments(int id) => '/customers/$id/comments';

  /// «سجل المتابعة» of one customer.
  static String customerFollowups(int id) => '/customers/$id/followups';

  /// «محفظة العميل» — خلف `customers.wallet.view`. Docs/payments/CUSTOMER-WALLET.md.
  static const String customerWalletPath = '/customers/:id/wallet';

  static String customerWallet(int id) => '/customers/$id/wallet';

  /// «المعاملات المالية» — كل المحافظ، تحت «المالية».
  static const String walletTransactions = '/wallet-transactions';

  /// «محفظة الموظف» — خلف `users.wallet.view`. Docs/employees/EMPLOYEE-WALLET-DESIGN.md.
  static const String employeeWalletPath = '/employees/:id/wallet';

  static String employeeWallet(int id) => '/employees/$id/wallet';

  /// «إشعارات الهاتف» — which group notifications wake this employee's phone. Behind
  /// `users.manage`. Docs/notifications/PUSH-PREFERENCES.md.
  static const String employeeNotificationsPath = '/employees/:id/notifications';

  static String employeeNotifications(int id) => '/employees/$id/notifications';

  /// «محفظتي» — لكل موظف بلا صلاحية. **الخادم يكتب هذا المسار في الإشعار**، فلا يتغيّر وحده.
  static const String myWallet = '/my-wallet';

  /// «طرق الدفع الإلكتروني» وحدودها.
  static const String onlinePaymentMethods = '/online-payments/methods';

  /// A supplier's notes. Nested under the supplier exactly as the customer's are, because that
  /// is what the API does and what a link should say.
  static const String vendorCommentsPath = '/vendors/:id/comments';

  static String vendorComments(int id) => '/vendors/$id/comments';

  /// Taking an order from this customer.
  ///
  /// **A child of the customer, and that is the design rather than a tidy URL.** An order does
  /// not change hands — `customer_id` is read on create and ignored afterwards — so the only
  /// correction for the wrong customer is to cancel the order and take it again. Naming the
  /// customer in the path instead of in a field on the form is what makes the wrong one
  /// unnameable. See NEW-ORDER-DESIGN.md.
  static const String newCustomerOrderPath = 'orders/new';

  static String newCustomerOrder(int customerId) =>
      '/customers/$customerId/orders/new';

  /// Any record's history. One screen for every model — see [AuditSubject].
  static const String activityLogPath = '/logs/:type/:id';

  static String activityLog(AuditSubject subject, int id) =>
      '/logs/${subject.path}/$id';

  static const String addProduct = '/products/new';

  /// «أرشيف المنتجات». **Declared before [productDetailPath]**, for the reason
  /// [archivedOrders] is: `:id` would capture the literal word «archive».
  static const String archivedProducts = '/products/archive';

  /// The same form, opened on a product that exists. A child of the detail route, because that
  /// is what it is: correcting *this* product.
  static const String editProductPath = 'edit';

  /// A product's photographs — the only place they can be changed after it is created.
  ///
  /// A child of the product for the reason the edit form is: it is about *this* product. The
  /// name travels as `extra` so the bar can say whose photos these are without a second
  /// request; a cold deep link carries none and the heading stands alone.
  static const String productImagesPath = 'images';

  static String productImages(int productId) => '/products/$productId/images';

  static String editProduct(int productId) => '/products/$productId/edit';

  /// One product, everything about it. Declared **after** `/products/new` below, because
  /// GoRouter matches in declaration order and `:id` would otherwise swallow the word `new`.
  static const String productDetailPath = '/products/:id';

  static String product(int id) => '/products/$id';

  /// One order, everything about it. Outside the shell, because opening an order is a task the
  /// user is *in* — the bottom bar claiming they are still browsing a tab would be wrong.
  static const String orderDetailPath = '/orders/:id';

  static String order(int id) => '/orders/$id';

  /// Every bundle — the list the orders area opens onto. Outside the shell, like one bundle.
  static const String orderBundles = '/order-bundles';

  /// One order bundle — the orders taken together for one customer.
  static const String orderBundlePath = '/order-bundles/:id';

  static String orderBundle(int id) => '/order-bundles/$id';

  /// The active print schedule ("Print schedule"). Outside the shell, like the bundle pages.
  static const String printSchedule = '/print-schedule';

  /// Closed schedules. Declared as a constant beside the detail path: the router must list it
  /// before [printScheduleDetailPath] or `history` is read as an id.
  static const String printScheduleHistory = '/print-schedule/history';

  /// Choosing the orders to put on the schedule.
  static const String printSchedulePick = '/print-schedule/pick';

  /// One closed schedule.
  static const String printScheduleDetailPath = '/print-schedule/:id';

  static String printScheduleDetail(int id) => '/print-schedule/$id';

  /// Moving one order. A screen of its own rather than a sheet, because a destination may ask
  /// for artwork — a picker, an upload, a library — and it pops with the updated order.
  static const String orderStatusPath = 'status';

  static String orderStatus(int id) => '/orders/$id/status';

  /// Changing what an order *says*: its lines, its discount and its artwork. A screen of its
  /// own for the same reason the move is one — it opens pickers and a keyboard, and it pops
  /// with whether anything was written.
  static const String orderEditPath = 'edit';

  static String editOrder(int id) => '/orders/$id/edit';

  static const String orderManagePath = 'manage';

  /// "Manage order lines": each line's quantity and stock quantity, as the server describes them.
  static String manageOrder(int id) => '/orders/$id/manage';

  /// An order's money: the three numbers, the ledger, and the two ways of writing to it.
  ///
  /// A screen of its own rather than a block on the order, because a ledger gets long — six rows
  /// each carrying a method, a reference, a date and a name is a screen's worth of reading, and
  /// under everything else the order says it was being scrolled past. It pops with whether
  /// anything was written.
  ///
  /// The order's number travels as `extra` so the title can say «#52» without this screen
  /// fetching a whole order to print four characters.
  static const String orderPaymentsPath = 'payments';

  static String orderPayments(int id) => '/orders/$id/payments';

  /// Everything written on the order, each note beside the status it was written at.
  ///
  /// The order travels as `extra` because the screen that opens it already holds one — a page
  /// that re-fetched what its caller has in hand would be a request per tap. A deep link brings
  /// nothing and the page loads it itself.
  static const String orderNotesPath = 'notes';

  static String orderNotes(int id) => '/orders/$id/notes';

  /// What the order moved in the warehouse — its draws, what came back, what was scrapped.
  /// The order's code travels as `extra`, for the title, the way it does to the payments.
  static const String orderStockMovementsPath = 'stock-movements';

  static String orderStockMovements(int id) => '/orders/$id/stock-movements';

  /// Choosing a point on the map. Outside the shell, and returns a `LatLng` through `pop`.
  static const String pickLocation = '/pick-location';
}

/// The app's navigation.
///
/// GoRouter only: no `Navigator.push(MaterialPageRoute(...))` anywhere. One router means deep
/// links, the Android back button and the browser's history all behave, and every one of those
/// is something an imperative push quietly breaks.
///
/// **Every builder here reads `state.payload`, never `state.extra`.** A screen opened for a
/// result carries its slot in the `extra` seat — see [PopResult] — and `payload` is that seat
/// with the slot lifted off it.
abstract final class AppRouter {
  /// الأقسام الأربعة في الشريط السفلي — تُفتح بـ`go` كما هي، فلا شيء تحتها يُرجع إليه.
  static const Set<String> _tabs = {Routes.home, Routes.orders, Routes.warehouse, Routes.customers};

  /// يفتح [target] بعد البوابة — شاشة البداية أو الدخول — على الويب.
  ///
  /// **الأقسام الأربعة كما هي، وما عداها فوق الرئيسية.** شاشاتُ التفاصيل مسجّلةٌ في أعلى الموجّه
  /// لا تحت `/`، فرابطٌ إليها يُفتح مباشرةً يبنيها وحدها: بلا سهم رجوع ولا طريقٍ إلى الرئيسية إلا
  /// بكتابة العنوان. فتُفتح الرئيسية أولاً ثم تُدفع الشاشة فوقها، كأن الموظف وصلها بيده — والشريطُ
  /// يبقى على رابطها.
  ///
  /// والدفعُ بعد الإطار لا معه: `push` يبني على ما يعرضه الموجّه الآن، وقبل أن يُعالَج `go` ذاك
  /// هو شاشة البداية نفسها.
  static void openReturned(String target) {
    final path = Uri.parse(target).path;

    if (_tabs.contains(path) || path == Routes.investorPortal) {
      instance.go(target);

      return;
    }

    instance.go(Routes.home);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(instance.push<void>(target)));
  }

  static final GoRouter instance = GoRouter(
    // Always the splash: it is the one place that decides whether there is a usable session,
    // so no other screen has to guess.
    initialLocation: Routes.splash,
    // على الويب وحده: `extra` يبقى عبر زرَّي المتصفّح — انظر [SessionExtraCodec].
    extraCodec: kIsWeb ? SessionExtraCodec() : null,
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      // Top level, beside the splash and the login screen rather than inside the shell — the
      // investor gets a page and no way out of it.
      GoRoute(
        path: Routes.investorPortal,
        // «تحديث جديد» على آيفون للمستثمر أيضاً — انظر [StoreUpdatePrompt].
        builder: (context, state) => const StoreUpdatePrompt(child: InvestorPortalPage()),
      ),
      // The staff screens, top level like every other detail screen in this file.
      GoRoute(
        path: Routes.investors,
        builder: (context, state) => const InvestorsPage(),
      ),
      GoRoute(
        path: '/investors/:id/statement',
        builder: (context, state) => InvestorStatementPage(
          investorId: int.parse(state.pathParameters['id']!),
          investorName: state.payload as String?,
        ),
      ),
      GoRoute(
        path: '/investors/:id/profit/:gate',
        // مقطعٌ ليس بوّابةً يعود إلى صفحة المستثمر، ولا يُخمَّن له جيب.
        redirect: (context, state) => ProfitGate.fromValue(state.pathParameters['gate']) == null
            ? Routes.investor(int.parse(state.pathParameters['id']!))
            : null,
        builder: (context, state) => ProfitSourcesPage(
          investorId: int.parse(state.pathParameters['id']!),
          gate: ProfitGate.fromValue(state.pathParameters['gate'])!,
        ),
      ),
      GoRoute(
        path: '/investors/:id',
        builder: (context, state) => InvestorDetailPage(
          investorId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: Routes.investorDeals,
        builder: (context, state) => const InvestorDealsPage(),
      ),
      GoRoute(
        path: Routes.investmentFund,
        builder: (context, state) => const InvestmentFundPage(),
      ),
      GoRoute(
        path: Routes.investmentPeriods,
        builder: (context, state) => const InvestmentPeriodsPage(),
      ),
      GoRoute(
        path: Routes.investmentPartners,
        builder: (context, state) => const InvestmentPartnersPage(),
      ),
      GoRoute(
        path: Routes.investmentCash,
        builder: (context, state) => const FundCashPage(),
      ),
      GoRoute(
        path: Routes.investmentOnOrder,
        builder: (context, state) => const FundGoodsOnOrderPage(),
      ),
      GoRoute(
        path: Routes.investmentShelf,
        builder: (context, state) => const FundShelfPage(),
      ),
      GoRoute(
        path: Routes.investmentInFlight,
        builder: (context, state) => const FundGoodsOutPage(stage: FundGoodsStage.inFlight),
      ),
      GoRoute(
        path: Routes.investmentReceivables,
        builder: (context, state) => const FundGoodsOutPage(stage: FundGoodsStage.uncollected),
      ),
      GoRoute(
        path: Routes.investmentProfitOwed,
        builder: (context, state) => const FundProfitOwedPage(),
      ),
      GoRoute(
        path: Routes.investmentExpenses,
        builder: (context, state) => const FundExpensesPage(),
      ),
      GoRoute(
        // خلف «/periods» لا أمامه: المسارُ الثابتُ أطولُ مطابقةً، ولا يبتلعه متغيّرٌ بعده.
        path: '/investment/periods/:id',
        builder: (context, state) => InvestmentPeriodPage(
          periodId: int.parse(state.pathParameters['id']!),
          periodCode: state.payload as String?,
          opensOn: state.uri.queryParameters['tab'] == 'expenses'
              ? PeriodTab.expenses
              : PeriodTab.orders,
        ),
      ),
      GoRoute(
        path: Routes.fundPurchase,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageInvestors) ? null : Routes.purchaseOrders,
        builder: (context, state) {
          final order = state.payload as PurchaseOrder?;

          return order == null
              ? const _UnknownPurchaseOrder()
              : FundPurchasePage(order: order);
        },
      ),
      GoRoute(
        path: Routes.investmentSettings,
        builder: (context, state) => const InvestmentSettingsPage(),
      ),
      GoRoute(
        path: Routes.customerMessages,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewCompanySettings) ? null : Routes.home,
        builder: (context, state) => const CustomerMessagesPage(),
      ),
      GoRoute(
        path: Routes.followups,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.workCustomerFollowups) ? null : Routes.home,
        builder: (context, state) => const FollowupsPage(),
      ),
      GoRoute(
        path: Routes.followupBoard,
        redirect: (context, state) => sl<Session>().canAny(const [
          AppPermission.viewAllCustomerFollowups,
          AppPermission.manageCustomerFollowups,
        ])
            ? null
            : Routes.home,
        builder: (context, state) => const FollowupBoardPage(),
      ),
      GoRoute(
        path: Routes.followupBoardAttempts,
        // No filter means the list was not opened from the board (a reload, a stray link):
        // the board is where the question is asked.
        redirect: (context, state) {
          final allowed = sl<Session>().canAny(const [
            AppPermission.viewAllCustomerFollowups,
            AppPermission.manageCustomerFollowups,
          ]);

          if (!allowed) return Routes.home;

          return state.payload is FollowupAttemptsFilter ? null : Routes.followupBoard;
        },
        builder: (context, state) =>
            FollowupAttemptsPage(filter: state.payload! as FollowupAttemptsFilter),
      ),
      GoRoute(
        path: Routes.followupWorkers,
        redirect: (context, state) => sl<Session>().canAny(const [
          AppPermission.viewAllCustomerFollowups,
          AppPermission.manageCustomerFollowups,
        ])
            ? null
            : Routes.home,
        builder: (context, state) => const FollowupWorkersPage(),
      ),
      GoRoute(
        path: Routes.followupReassign,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageCustomerFollowups) ? null : Routes.home,
        builder: (context, state) => const FollowupReassignPage(),
      ),
      GoRoute(
        path: Routes.followupsOfPath,
        redirect: (context, state) => sl<Session>().canAny(const [
          AppPermission.viewAllCustomerFollowups,
          AppPermission.manageCustomerFollowups,
        ])
            ? null
            : Routes.home,
        builder: (context, state) => FollowupsPage(
          assigneeId: int.parse(state.pathParameters['id']!),
          assigneeName: state.payload as String?,
        ),
      ),
      GoRoute(
        path: Routes.followupSettings,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageCustomerFollowups) ? null : Routes.home,
        builder: (context, state) => const FollowupSettingsPage(),
      ),
      GoRoute(
        path: Routes.treasury,
        builder: (context, state) => const TreasuryPage(),
      ),
      // «محفظة العميل» و«المعاملات المالية» — محروستان هنا كما على أزرارهما، فلا يفتح رابطٌ عميق
      // شاشةً كلُّ طلبٍ فيها 403.
      GoRoute(
        path: Routes.customerWalletPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewCustomerWallets) ? null : Routes.home,
        builder: (context, state) => CustomerWalletPage(
          customerId: int.parse(state.pathParameters['id']!),
          customerName: state.payload as String?,
        ),
      ),
      GoRoute(
        path: Routes.walletTransactions,
        // One screen for four lists, each behind its own permission: any one opens it, and it
        // shows what the reader holds.
        redirect: (context, state) =>
            sl<Session>().canAny(const [
              AppPermission.viewCustomerWallets,
              AppPermission.viewEmployeeWallets,
              AppPermission.approveEmployeeWithdrawals,
              AppPermission.viewOnlinePayments,
            ])
            ? null
            : Routes.home,
        builder: (context, state) =>
            WalletTransactionsPage(opensOn: state.uri.queryParameters['tab']),
      ),
      // «محفظتي» بلا حارس: كل موظفٍ يقرأ محفظته، والمصمم يصلها وهو خارج إطار التطبيق.
      GoRoute(path: Routes.myWallet, builder: (context, state) => const MyWalletPage()),
      GoRoute(
        path: Routes.onlinePaymentMethods,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewOnlinePayments) ? null : Routes.home,
        builder: (context, state) => const OnlinePaymentMethodsPage(),
      ),
      // «مراجعة وتسوية الدفعات» — guarded here as well as on its card in «حالات الدفع», so a deep
      // link cannot reach a screen whose every request answers 403. Either grant opens it: the
      // page shows each person the tabs their grants allow.
      GoRoute(
        path: Routes.paymentSettlement,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.reviewOrderPayments) ||
                sl<Session>().can(AppPermission.settleOrderPayments)
            ? null
            : Routes.home,
        builder: (context, state) => const PaymentSettlementPage(),
      ),
      // كل طلبات هذه الشاشات ترجع 403 لمن لا يملك الصلاحية، فلا يصلها رابطٌ مباشر.
      GoRoute(
        path: Routes.nawrisSettlement,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.settleOrders) ? null : Routes.home,
        builder: (context, state) => const NawrisSettlementPage(),
      ),
      GoRoute(
        path: Routes.nawrisGeography,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewCarrierParcels) ? null : Routes.home,
        builder: (context, state) => const NawrisGeographyPage(),
      ),
      GoRoute(
        path: Routes.nawrisSettlementImports,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.settleOrders) ? null : Routes.home,
        builder: (context, state) => const NawrisSettlementImportsPage(),
      ),
      GoRoute(
        path: '${Routes.nawrisSettlementImports}/:id',
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.settleOrders) ? null : Routes.home,
        builder: (context, state) =>
            NawrisSettlementImportPage(importId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.treasurySettings,
        // لمن يدير الخزينة وحده، كبقية المسارات المحروسة: رابطٌ عميق لا يفتحها لغيره.
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageTreasury) ? null : Routes.treasury,
        builder: (context, state) => const TreasurySettingsPage(),
      ),
      GoRoute(
        path: Routes.treasuryAccountOrder,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageTreasury) ? null : Routes.treasury,
        builder: (context, state) => const TreasuryAccountOrderPage(),
      ),
      GoRoute(
        path: Routes.expenseCategories,
        builder: (context, state) => const ExpenseCategoriesPage(),
      ),
      GoRoute(
        path: Routes.newInstantOrder,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.createInstantOrders) ? null : Routes.home,
        builder: (context, state) => const InstantOrderPage(),
      ),
      GoRoute(
        path: '/instant-orders/:id/edit',
        redirect: (context, state) {
          final id = int.parse(state.pathParameters['id']!);

          // Without the grant, or without the order in hand (a deep link), the order itself.
          return sl<Session>().can(AppPermission.updateInstantOrders) && state.payload is Order
              ? null
              : Routes.order(id);
        },
        builder: (context, state) => InstantOrderPage(editing: state.payload as Order?),
      ),
      GoRoute(
        path: Routes.branches,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageBranches) ? null : Routes.home,
        builder: (context, state) => const BranchesPage(),
      ),
      GoRoute(
        path: '/treasury/accounts/:id',
        builder: (context, state) => TreasuryAccountPage(
          accountId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/investor-deals/:id/orders',
        builder: (context, state) => DealOrdersPage(
          dealId: int.parse(state.pathParameters['id']!),
          dealCode: state.payload as String?,
        ),
      ),
      GoRoute(
        path: '/investor-deals/:id',
        builder: (context, state) => InvestorDealDetailPage(
          dealId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginPage(),
      ),
      // The signed-in app lives inside one shell: a single app bar, a single bottom bar, and a
      // branch per tab. Each branch keeps its own stack, so switching tabs and coming back
      // lands where the user left off instead of rebuilding from the top.
      StatefulShellRoute.indexedStack(
        // حول الإطار لا حول تبويب: يُبنى مرّةً ويبقى، فيُسأل App Store عند الدخول لا عند كل تبويب.
        builder: (context, state, navigationShell) =>
            StoreUpdatePrompt(child: RootPage(navigationShell: navigationShell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.orders,
                builder: (context, state) => const OrdersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.warehouse,
                // The tab hides for an account without the grant — see [RootPage] — and this
                // is the boundary behind that courtesy: a deep link, a notification tap or a
                // stale back-stack entry cannot select a tab whose every request would 403.
                redirect: (context, state) =>
                    sl<Session>().can(AppPermission.viewInventory)
                    ? null
                    : Routes.home,
                builder: (context, state) => const InventoryTabPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.customers,
                builder: (context, state) => const PartiesPage(),
              ),
            ],
          ),
        ],
      ),

      // Outside the shell on purpose, even though `/warehouse` itself is a tab now: a room of
      // shelves is a place the user goes *to*, so it covers the tabs the way `/orders/:id`
      // does. Guarded each on its own, because there is no guarded parent to inherit from —
      // `can()` answers synchronously, so a deep link cannot open either.
      GoRoute(
        path: Routes.warehouseStocksPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewInventory) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          // A deep link is somebody else's text; `extra` is ours and is absent on one. The
          // screen copes with a missing warehouse — it cannot cope with a missing id.
          return id == null
              ? const _UnknownWarehouse()
              : WarehouseStocksPage(
                  warehouseId: id,
                  warehouse: state.payload as Warehouse?,
                );
        },
      ),
      // The ledger for one place — and, when a shelf hands its own row over as `extra`,
      // for one size in that place. Both are the same list asked a narrower question, so
      // they are one route rather than two.
      GoRoute(
        path: Routes.warehouseMovementsPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewInventory) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) return const _UnknownWarehouse();

          // `extra` is ours and is absent on a deep link, which is exactly why the screen
          // has to work without it: the wider feed is still a correct answer.
          final shelf =
              state.payload as ({Warehouse? warehouse, WarehouseStock stock})?;

          return StockMovementsPage(
            warehouseId: id,
            warehouseName: shelf?.warehouse?.name,
            stock: shelf?.stock,
          );
        },
      ),
      GoRoute(
        path: Routes.stockMovements,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewInventory) ? null : Routes.home,
        builder: (context, state) => const StockMovementsPage(),
      ),
      // Declared **before** `/stock-items`, and that ordering is load-bearing the day a
      // `/stock-items/:id` joins them: `:id` declared first captures the literal word «form»
      // and `int.parse('form')` throws on the way in. The same trap `/vendors/form` sits beside.
      //
      // Guarded on *managing* inventory rather than viewing it, and it falls back to the list
      // rather than home — the pattern `/vendors/form` and `/products/new` set. A deep link, a
      // notification tap or a stale back-stack entry must not open a form whose only possible
      // ending is a 403, and somebody who may read the shelves should land on them.
      GoRoute(
        path: Routes.stockItemForm,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageInventory)
            ? null
            : Routes.stockItems,
        builder: (context, state) {
          // `extra` is ours and is absent on a deep link. Both fields are optional anyway —
          // nothing carried means «open a new shelf under no material», which is a real answer.
          final args = state.payload as StockItemFormArgs?;

          return StockItemFormPage(item: args?.item, group: args?.group);
        },
      ),
      // The shelves, and the materials they are sizes of. Outside the shell for the reason
      // `/warehouse/:id/stocks` is: reference data is a place the user goes *to*, and the bottom
      // bar claiming they are still browsing a tab would be wrong. Guarded each on its own,
      // because there is no guarded parent to inherit from.
      GoRoute(
        path: Routes.stockItems,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewInventory) ? null : Routes.home,
        builder: (context, state) => const StockItemsPage(),
      ),
      GoRoute(
        path: Routes.stockItemGroups,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewInventory) ? null : Routes.home,
        builder: (context, state) => const StockItemGroupsPage(),
      ),
      // No `/reports/:id` sibling to be shadowed by, so nothing here is ordering-sensitive.
      // Guarded like every other screen whose every request would answer 403 without the grant.
      GoRoute(
        path: Routes.profitAndLoss,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewProfitAndLossReport)
            ? null
            : Routes.home,
        builder: (context, state) => const ProfitAndLossPage(),
      ),
      GoRoute(
        path: Routes.profitAndLossDiscounts,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewProfitAndLossReport)
            ? null
            : Routes.home,
        builder: (context, state) => DiscountedOrdersPage(
          from: state.uri.queryParameters['from'] ?? '',
          to: state.uri.queryParameters['to'] ?? '',
        ),
      ),
      // **Guarded by its own grant, never by the one above.** The whole point of a separate
      // permission is that the press and the warehouse can be shown their own output without
      // being shown the shop's margin; reusing `reports.pnl.view` here would quietly undo it.
      GoRoute(
        path: Routes.salesStatistics,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewSalesStatisticsReport)
            ? null
            : Routes.home,
        builder: (context, state) => const SalesStatisticsPage(),
      ),
      // Declared **before** `/orders/:id`, or go_router reads the literal word «filter» as an
      // id and `int.parse` throws — the same trap `/products/new` sits beside.
      GoRoute(
        path: Routes.ordersFiltered,
        builder: (context, state) {
          final filter = state.payload as OrdersFilter?;

          // A deep link carries no `extra`. Rather than an error screen, it answers the widest
          // honest version of the question it was given.
          return FilteredOrdersPage(
            filter: filter ?? const OrdersFilter(title: 'الطلبيات'),
          );
        },
      ),
      // Declared **before** `/orders/:id` too, and for exactly the reason above it: `:id` would
      // otherwise capture the literal word «archive». Guarded on its own grant, because there
      // is no guarded parent to inherit one from — `can()` answers synchronously, so a deep
      // link, a notification tap or a stale back-stack entry cannot open it either.
      GoRoute(
        path: Routes.archivedOrders,
        redirect: (context, state) => sl<Session>().can(AppPermission.viewOrderArchive)
            ? null
            : Routes.home,
        builder: (context, state) => const ArchivedOrdersPage(),
      ),
      // Declared before `/order-bundles/:id`, so the list is not read as a bundle id.
      GoRoute(
        path: Routes.orderBundles,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewOrders) ? null : Routes.home,
        builder: (context, state) => const OrderBundlesPage(),
      ),
      GoRoute(
        path: Routes.orderBundlePath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewOrders) ? null : Routes.home,
        builder: (context, state) =>
            OrderBundlePage(bundleId: int.parse(state.pathParameters['id']!)),
      ),
      // The print schedule. Guarded on its own grant: `can()` answers synchronously, so a deep
      // link or a stale back-stack entry cannot open it either. The history and pick pages join
      // before `:id`, or the router reads their words as an id.
      GoRoute(
        path: Routes.printSchedule,
        redirect: (context, state) =>
            sl<Session>().canReadPrintSchedule ? null : Routes.home,
        builder: (context, state) => const PrintSchedulePage(),
      ),
      // Before `:id`, or `pick` is read as an id. Managers only; the source rides as the payload
      // and a deep link without one means the ready-to-print list.
      GoRoute(
        path: Routes.printSchedulePick,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.managePrintSchedule) ? null : Routes.home,
        builder: (context, state) => PrintSchedulePickPage(
          source: state.payload as PickSource? ?? PickSource.readyToPrint,
        ),
      ),
      GoRoute(
        path: Routes.printScheduleHistory,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.managePrintSchedule) ? null : Routes.home,
        builder: (context, state) => const PastPrintSchedulesPage(),
      ),
      GoRoute(
        path: Routes.printScheduleDetailPath,
        redirect: (context, state) {
          final session = sl<Session>();
          if (!session.canReadPrintSchedule) return Routes.home;

          // A schedule by id is the history's link, and a closed one needs manage: the server
          // refuses a viewer. A viewer's link lands on the active schedule, which they can read,
          // rather than on an error. So does a word that is not an id (a page not built yet).
          final isId = int.tryParse(state.pathParameters['id']!) != null;
          final canOpen = session.can(AppPermission.managePrintSchedule);

          return isId && canOpen ? null : Routes.printSchedule;
        },
        builder: (context, state) =>
            PrintSchedulePage(scheduleId: int.parse(state.pathParameters['id']!)),
      ),
      // Declared outside the shell and *after* the tab, so `/orders` still selects the tab
      // while `/orders/7` covers it.
      GoRoute(
        path: Routes.orderDetailPath,
        builder: (context, state) =>
            OrderDetailPage(orderId: int.parse(state.pathParameters['id']!)),
        routes: [
          // A child of the order, because that is what it is: moving *this* order. No guard of
          // its own — which moves are on offer, and to whom, is a question only the server
          // answers, and the screen shows what it was sent.
          GoRoute(
            path: Routes.orderStatusPath,
            builder: (context, state) => OrderStatusPage(
              orderId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: Routes.orderEditPath,
            builder: (context, state) =>
                OrderEditPage(orderId: int.parse(state.pathParameters['id']!)),
          ),
          // Apart from "Edit order", which keeps its locks whoever opens it. No guard of its
          // own: the button is drawn only where the server described the screen, and the server
          // asks the grant again.
          GoRoute(
            path: Routes.orderManagePath,
            builder: (context, state) =>
                OrderManagePage(orderId: int.parse(state.pathParameters['id']!)),
          ),
          // No guard: the notes are part of the order, and anybody who reached the order has
          // already been allowed to read them.
          GoRoute(
            path: Routes.orderNotesPath,
            builder: (context, state) => OrderNotesPage(
              orderId: int.parse(state.pathParameters['id']!),
              order: state.payload is Order ? state.payload! as Order : null,
            ),
          ),
          // Guarded here rather than only on the arm that opens it, so a deep link cannot walk
          // past the check — the API refuses too, and this is what stops the screen 403ing in
          // front of somebody instead of never opening.
          GoRoute(
            path: Routes.orderPaymentsPath,
            redirect: (context, state) =>
                sl<Session>().can(AppPermission.viewOrderPayments)
                ? null
                : Routes.order(int.parse(state.pathParameters['id']!)),
            builder: (context, state) => OrderPaymentsPage(
              orderId: int.parse(state.pathParameters['id']!),
              orderCode: state.payload is String ? state.payload! as String : '',
            ),
          ),
          // `inventory.view`, the ledger's own grant — guarded here for the reason the payments
          // are: a deep link must not reach a screen whose every request answers 403.
          GoRoute(
            path: Routes.orderStockMovementsPath,
            redirect: (context, state) =>
                sl<Session>().can(AppPermission.viewInventory)
                ? null
                : Routes.order(int.parse(state.pathParameters['id']!)),
            builder: (context, state) => StockMovementsPage(
              orderId: int.parse(state.pathParameters['id']!),
              orderCode: state.payload is String ? state.payload! as String : null,
            ),
          ),
        ],
      ),
      // Declared **before** the list, so the literal word is not captured by a sibling and,
      // as with `/products/new`, guarded on the permission its every request would need.
      GoRoute(
        path: Routes.vendorForm,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageVendors)
            ? null
            : Routes.vendors,
        builder: (context, state) =>
            VendorFormPage(vendor: state.payload as Vendor?),
      ),
      GoRoute(
        path: Routes.vendors,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewVendors) ? null : Routes.home,
        builder: (context, state) => const VendorsPage(),
      ),
      // تذاكر التصميم. The form is declared **before** the list and before `:id`, for the same
      // reason the shortage form is: «form» must not be read as an id.
      GoRoute(
        path: Routes.designTicketForm,
        redirect: (context, state) => sl<Session>().can(AppPermission.manageDesignTickets)
            ? null
            : Routes.designTickets,
        // The customer arrives as `extra`; there is no customer picker on the form, because a
        // ticket is always raised from a customer's own screen.
        // Or, from inside an order, a `DesignTicketForOrder` carrying the customer and the order
        // the ticket is linked to (PRINT-COLORS.md §10).
        builder: (context, state) => switch (state.payload) {
          final DesignTicketForOrder forOrder => DesignTicketFormPage(
            customer: forOrder.customer,
            forOrder: forOrder,
          ),
          final Customer customer => DesignTicketFormPage(customer: customer),
          _ => const _UnknownDesignTicket(),
        },
      ),
      GoRoute(
        path: Routes.designTickets,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewDesignTickets) ? null : Routes.home,
        builder: (context, state) => const DesignTicketsPage(),
      ),
      // أيٌّ من الصفّين يفتحها — والشاشةُ نفسها تُظهر التبويبَ الذي يملكه القارئ وحده.
      GoRoute(
        path: Routes.tickets,
        redirect: (context, state) {
          final session = sl<Session>();

          return session.can(AppPermission.viewDesignTickets) ||
                  session.can(AppPermission.viewSupportTickets)
              ? null
              : Routes.home;
        },
        builder: (context, state) => const TicketsPage(),
      ),
      GoRoute(
        path: Routes.designTicketsFiltered,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewDesignTickets) ? null : Routes.home,
        // A deep link carries no `extra`. Rather than an error screen, it answers the widest
        // honest version of the question it was given.
        builder: (context, state) =>
            DesignTicketsPage(filter: state.payload as DesignTicketsFilter?),
      ),
      GoRoute(
        path: Routes.designTicketDetailPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewDesignTickets) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null ? const _UnknownDesignTicket() : DesignTicketDetailPage(ticketId: id);
        },
        routes: [
          // The conversation — the internal tickets' chat, with photos and voice notes
          // (DESIGN-TICKET-CHAT). Behind `design_tickets.view` like the ticket itself: writing is
          // part of doing the work, not a privilege over it, and the server narrows it to readers
          // who may see this particular ticket, so a colleague's thread is a 404. **The path is the
          // one the notes lived on**, so yesterday's notifications still open it.
          GoRoute(
            path: Routes.designTicketCommentsPath,
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');

              return id == null
                  ? const _UnknownDesignTicket()
                  : DesignTicketThreadPage(ticketId: id);
            },
          ),
        ],
      ),
      // النواقص. The form is declared **before** the list and before `:id`, so the literal word
      // «form» is not read as an id.
      GoRoute(
        path: Routes.shortageForm,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageShortages) ? null : Routes.shortages,
        // The shortage arrives as `extra` when the form is opened to correct one, and not at all
        // when it is opened to write a new one down.
        builder: (context, state) =>
            ShortageFormPage(shortage: state.payload is Shortage ? state.payload! as Shortage : null),
      ),
      // Declared before `:id` like the form, so «supply» is never read as an id.
      GoRoute(
        path: Routes.shortageSupply,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.recordShortageSupplies) ? null : Routes.shortages,
        // A deep link carries no نقص, and the screen is about one. Rather than an error page it
        // sends the reader to the list, where they can open the one they meant.
        builder: (context, state) => state.payload is Shortage
            ? RecordSupplyPage(shortage: state.payload! as Shortage)
            : const ShortagesPage(),
      ),
      GoRoute(
        path: Routes.shortages,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewShortages) ? null : Routes.home,
        builder: (context, state) => const ShortagesPage(),
      ),
      GoRoute(
        path: Routes.shortagesFiltered,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewShortages) ? null : Routes.home,
        // A deep link carries no `extra`. Rather than an error screen, it answers the widest
        // honest version of the question it was given.
        builder: (context, state) =>
            ShortagesPage(filter: state.payload as ShortagesFilter?),
      ),
      GoRoute(
        path: Routes.shortageDetailPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewShortages) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null ? const _UnknownShortage() : ShortageDetailPage(shortageId: id);
        },
      ),
      // Declared **before** the list and before `:id`, so the literal word «form» is not read
      // as an id — the same trap `/products/new` sits beside.
      GoRoute(
        path: Routes.purchaseOrderForm,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.managePurchaseOrders)
            ? null
            : Routes.purchaseOrders,
        builder: (context, state) => PurchaseOrderFormPage(
          // Both arrive as `extra` and only one is ever present: an order when the form is
          // opened to correct it, a vendor when it is opened from that supplier's screen.
          order: state.payload is PurchaseOrder
              ? state.payload! as PurchaseOrder
              : null,
          vendor: state.payload is Vendor ? state.payload! as Vendor : null,
        ),
      ),
      // Before `:id` for the same reason the form is, and behind `investors.manage`: this
      // creates a deal and moves investors' money — the buyer who raises an order is not who
      // decides that.
      // Carries its context as `extra` — a warehouse when opened from a balances screen, a
      // `MovementContext` when opened from one shelf, and neither on a deep link, where every
      // question is asked.
      GoRoute(
        path: Routes.recordStockMovement,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageInventory) ? null : Routes.home,
        builder: (context, state) => RecordMovementPage(
          warehouse: state.payload is Warehouse ? state.payload! as Warehouse : null,
          context: state.payload is MovementContext ? state.payload! as MovementContext : null,
        ),
      ),
      GoRoute(
        path: Routes.purchaseOrderFunding,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageInvestors)
            ? null
            : Routes.purchaseOrders,
        builder: (context, state) {
          final order = state.payload as PurchaseOrder?;

          // A deep link carries no `extra`, and there is no order to fund without one.
          return order == null
              ? const _UnknownPurchaseOrder()
              : FundPurchaseOrderPage(order: order);
        },
      ),
      GoRoute(
        path: Routes.purchaseOrderReturn,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.returnPurchaseOrders)
            ? null
            : Routes.purchaseOrders,
        builder: (context, state) {
          final order = state.payload as PurchaseOrder?;

          return order == null
              ? const _UnknownPurchaseOrder()
              : ReturnToVendorPage(order: order);
        },
      ),
      GoRoute(
        path: Routes.purchaseOrders,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewPurchaseOrders)
            ? null
            : Routes.home,
        builder: (context, state) => const PurchaseOrdersPage(),
      ),
      // Declared **before** `/purchase-orders/:id`, or go_router reads the literal word
      // «filter» as an id — the same trap `/orders/filter` sits beside.
      GoRoute(
        path: Routes.purchaseOrdersFiltered,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewPurchaseOrders)
            ? null
            : Routes.home,
        builder: (context, state) {
          final filter = state.payload as PurchaseOrdersFilter?;

          // A deep link carries no `extra`. Rather than an error screen, it answers the widest
          // honest version of the question it was given.
          return FilteredPurchaseOrdersPage(
            filter: filter ?? const PurchaseOrdersFilter(title: 'أوامر الشراء'),
          );
        },
      ),
      GoRoute(
        path: Routes.purchaseOrderDetailPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewPurchaseOrders)
            ? null
            : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null
              ? const _UnknownPurchaseOrder()
              : PurchaseOrderDetailPage(purchaseOrderId: id);
        },
      ),
      // After `/vendors/form`, and that ordering is load-bearing: declared first, `:id` would
      // capture the literal word and `int.parse('form')` would throw on the way in.
      // The supplier's notes, nested under the supplier — declared before the detail route so
      // `:id` cannot swallow it, the same ordering `/vendors/form` needs.
      GoRoute(
        path: Routes.vendorCommentsPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewVendors) ? null : Routes.home,
        builder: (context, state) => CommentsPage(
          subject: CommentSubject.vendor(int.parse(state.pathParameters['id']!)),
          // Whose notes these are, without a second request. Null on a cold deep link.
          ownerName: state.payload as String?,
        ),
      ),
      GoRoute(
        path: Routes.vendorDetailPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewVendors) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          // A deep link is somebody else's text; `extra` is ours and is absent on one. The
          // screen copes with a missing vendor — it cannot cope with a missing id.
          return id == null
              ? const _UnknownVendor()
              : VendorDetailPage(vendorId: id, vendor: state.payload as Vendor?);
        },
      ),
      // Declared **before** the list, so the literal word is not captured by a sibling and, as
      // with `/products/new`, guarded on the permission its every request would need.
      GoRoute(
        path: Routes.shippingCompanyForm,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageShippingCompanies)
            ? null
            : Routes.shippingCompanies,
        builder: (context, state) =>
            ShippingCompanyFormPage(company: state.payload as ShippingCompany?),
      ),
      GoRoute(
        path: Routes.shippingCompanies,
        builder: (context, state) => const ShippingCompaniesPage(),
      ),
      // Reading is granted to every role, so the route carries no guard of its own; the screen
      // hides the controls a reader cannot use, and the server refuses either way.
      GoRoute(
        path: Routes.businessFields,
        builder: (context, state) => const BusinessFieldsPage(),
      ),
      // Guarded on reading the catalogue, which is what its every request needs: the screen
      // hides the controls an account without `products.manage` cannot use, and the server
      // refuses either way.
      GoRoute(
        path: Routes.productCategories,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewProducts) ? null : Routes.home,
        builder: (context, state) => const ProductCategoriesPage(),
      ),
      // Declared **before** the list, so the literal word «form» is not captured by a sibling —
      // the same trap `/products/new` sits beside — and guarded on the permission its every
      // request would need.
      GoRoute(
        path: Routes.manufacturingCostRateForm,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageManufacturingCostRates)
            ? null
            : Routes.manufacturingCostRates,
        // `extra` is ours, and the screen works without it: a cold link opens «معدل تكلفة جديد».
        builder: (context, state) => ManufacturingCostRateFormPage(
          rate: state.payload as ManufacturingCostRate?,
        ),
      ),
      GoRoute(
        path: Routes.manufacturingCostRates,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewManufacturingCostRates)
            ? null
            : Routes.home,
        builder: (context, state) => const ManufacturingCostRatesPage(),
      ),
      GoRoute(
        path: Routes.cities,
        builder: (context, state) => const CitiesPage(),
        routes: [
          GoRoute(
            path: Routes.cityRegionsPath,
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');

              // A deep link is somebody else's text; `extra` is ours and is absent on one.
              // The screen copes with a missing city — it cannot cope with a missing id.
              return id == null
                  ? const _UnknownCity()
                  : CityRegionsPage(cityId: id, city: state.payload as City?);
            },
          ),
        ],
      ),
      // Access management. Guarded the same way `/products/new` is: `can()` answers
      // synchronously, so a deep link, a notification tap or a stale back-stack entry cannot
      // open a screen whose every request would answer 403.
      // Declared **before** `/employees`, so the more specific path is not shadowed — and with
      // the stricter guard, because creating an account is the administrator's alone while
      // reading the list is a permission anyone may be granted.
      GoRoute(
        path: Routes.addEmployee,
        // The only route in this file guarded by a role rather than a permission. The server
        // enforces it with a gate ability that cannot be ticked onto a role; this is the
        // matching courtesy, so a deep link cannot open a form whose only ending is a 403.
        redirect: (context, state) =>
            sl<Session>().isAdmin ? null : Routes.home,
        builder: (context, state) => const AddEmployeePage(),
      ),
      // Before `/employees/:id`, for the reason `/employees/new` is before both: go_router
      // matches in declaration order, and `new` would otherwise be read as an id.
      GoRoute(
        path: Routes.editEmployeePath,
        // `users.manage`, unlike the two above it: reading the list is one permission, and
        // correcting somebody's details is another.
        redirect: (context, state) {
          if (!sl<Session>().can(AppPermission.manageUsers)) return Routes.home;

          // The employee comes through `extra`, which a deep link cannot carry — so a pasted
          // URL lands on the screen that *can* fetch them rather than on an empty form.
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return state.payload == null && id != null ? Routes.employee(id) : null;
        },
        builder: (context, state) {
          final user = state.payload as AuthUser?;

          return user == null
              ? const _UnknownEmployee()
              : EmployeeFormPage(user: user);
        },
      ),
      // خلف `users.wallet.view` لا `users.view`: من يصرف الرواتب قد لا يدير الحسابات.
      GoRoute(
        path: Routes.employeeWalletPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewEmployeeWallets) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null
              ? const _UnknownEmployee()
              : EmployeeWalletPage(userId: id, employeeName: state.payload as String?);
        },
      ),
      GoRoute(
        path: Routes.employeeNotificationsPath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageUsers) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null
              ? const _UnknownEmployee()
              : PushPreferencesPage(userId: id, employeeName: state.payload as String?);
        },
      ),
      GoRoute(
        path: Routes.employees,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewUsers) ? null : Routes.home,
        builder: (context, state) => const EmployeesPage(),
      ),
      GoRoute(
        path: Routes.employeePath,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewUsers) ? null : Routes.home,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null
              ? const _UnknownEmployee()
              : EmployeeDetailPage(userId: id);
        },
      ),
      GoRoute(
        path: Routes.newRole,
        redirect: _requiresRoleManagement,
        builder: (context, state) => const RoleFormPage(),
      ),
      // After `/roles/new`, and that ordering is load-bearing: go_router matches in declaration
      // order, so `:id` declared first would capture the literal `new` and `int.parse('new')`
      // would throw on the way into the detail screen.
      GoRoute(
        path: Routes.roles,
        redirect: _requiresRoleManagement,
        builder: (context, state) => const RolesPage(),
      ),
      GoRoute(
        path: Routes.roleDetailPath,
        redirect: _requiresRoleManagement,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null ? const _UnknownRole() : RoleDetailPage(roleId: id);
        },
        routes: [
          GoRoute(
            path: 'edit',
            // `extra` carries the role the user was just looking at, so the form opens with its
            // name and ticks already in place instead of fetching what the caller already held.
            //
            // **وبلا `extra` إلى الدور نفسه، لا إلى نموذجٍ فارغ.** النموذج بلا دورٍ نموذجُ «دور
            // جديد»، فرابطُ تعديلٍ فُتح من جديد — تحديثٌ للصفحة على الويب — كان يصير إنشاءَ دورٍ
            // ثانٍ باسمٍ فارغ. من صفحة الدور يُفتح التعديل ثانيةً بدوره كاملاً.
            redirect: (context, state) => state.payload == null
                ? Routes.role(int.parse(state.pathParameters['id']!))
                : null,
            builder: (context, state) =>
                RoleFormPage(role: state.payload as Role?),
          ),
        ],
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      // بلا `redirect`: لا بيانات خلف هذه الشاشة تُحجب، فليس ثمّة ما يُمنع منه أحد — حجبُ
      // مولّد رمز QR عن موظف هو منعُه من أداةِ حاسبة.
      GoRoute(
        path: Routes.qrTool,
        builder: (context, state) => const QrToolPage(),
        routes: [
          GoRoute(
            path: 'pick',
            builder: (context, state) => const QrToolPage.picking(),
          ),
        ],
      ),
      GoRoute(
        path: Routes.priceCalculator,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewProducts) ? null : Routes.home,
        builder: (context, state) => const PriceCalculatorPage(),
      ),
      GoRoute(
        path: Routes.bagPreview,
        builder: (context, state) => BagPreviewPage(
          initialDesign: state.payload as PickedFile?,
        ),
      ),
      GoRoute(
        path: Routes.previewMockups,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.managePreviewMockups) ? null : Routes.bagPreview,
        builder: (context, state) => const PreviewMockupsPage(),
      ),
      // The literal `new` is registered before `:id`, so it is not read as an id.
      GoRoute(
        path: Routes.newPreviewMockup,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.managePreviewMockups) ? null : Routes.bagPreview,
        builder: (context, state) => const PreviewMockupFormPage(),
      ),
      GoRoute(
        path: '/tools/preview-mockups/:id',
        redirect: (context, state) {
          if (!sl<Session>().can(AppPermission.managePreviewMockups)) return Routes.bagPreview;

          // No item to edit (a refresh or a deep link drops `extra`): back to the list.
          return state.payload is PreviewMockup ? null : Routes.previewMockups;
        },
        builder: (context, state) => PreviewMockupFormPage(mockup: state.payload! as PreviewMockup),
      ),
      // التذاكر الداخلية — بلا `redirect`: لا صلاحية لها، والخادمُ يحكم على كل صف. والحرفيّان قبل
      // `:id`، فلا تُقرأ «new» و«filter» رقمَي تذكرة.
      GoRoute(
        path: Routes.internalTickets,
        builder: (context, state) => const InternalTicketsPage(),
      ),
      GoRoute(
        path: Routes.internalTicketsFiltered,
        builder: (context, state) =>
            InternalTicketsPage(subject: state.payload as InternalTicketSubject?),
      ),
      GoRoute(
        path: Routes.newInternalTicket,
        builder: (context, state) =>
            NewInternalTicketPage(subject: state.payload as InternalTicketSubject?),
      ),
      GoRoute(
        path: Routes.internalTicketPath,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null ? const InternalTicketsPage() : InternalThreadPage(ticketId: id);
        },
      ),
      GoRoute(
        path: Routes.supportTickets,
        builder: (context, state) => const SupportTicketsPage(),
        routes: [
          // `:id` under the queue, so popping the thread returns to the list it came from — and
          // returns the ticket with it, which is what saves the list a refetch.
          GoRoute(
            path: ':id',
            builder: (context, state) => TicketThreadPage(
              ticketId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (context, state) => const NotificationsPage(),
        routes: [
          // `can:notifications.broadcast` on the server is the boundary; the PermissionGate on
          // the button that reaches this is a courtesy. Never relax the server check because
          // the app hides the entry.
          GoRoute(
            path: 'compose',
            builder: (context, state) => const ComposeAnnouncementPage(),
          ),
        ],
      ),
      // Declared beside them rather than nested under the العملاء branch: `/customers` has no
      // sub-routes, so this is the only thing `/customers/new` can match, and the form covers
      // the tabs instead of leaving a bottom bar the user can wander off through mid-entry.
      GoRoute(
        path: Routes.addCustomer,
        builder: (context, state) => const AddCustomerPage(),
      ),
      // After `/customers/new`, and that ordering is load-bearing: go_router matches in
      // declaration order, so `:id` declared first would capture the literal `new` and
      // `int.parse('new')` would throw on the way into the detail screen.
      GoRoute(
        path: Routes.customerDetail,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          return id == null
              ? const _UnknownCustomer()
              : CustomerDetailPage(customerId: id);
        },
        routes: [
          GoRoute(
            path: 'edit',
            // بلا `extra` إلى صفحة العميل لا إلى «إضافة عميل» — السببُ نفسه الذي عند تعديل الدور:
            // رابطُ تعديلٍ يُفتح من جديد كان سيُنشئ عميلاً ثانياً.
            redirect: (context, state) => state.payload == null
                ? Routes.customer(int.parse(state.pathParameters['id']!))
                : null,
            builder: (context, state) =>
                AddCustomerPage(customer: state.payload as Customer?),
          ),
          GoRoute(
            path: 'designs',
            builder: (context, state) => CustomerDesignsPage(
              customerId: int.parse(state.pathParameters['id']!),
              // The name, so the bar can say whose library this is without a second request.
              // Null on a cold deep link, where the heading stands alone.
              customerName: state.payload as String?,
            ),
          ),
          GoRoute(
            path: 'comments',
            builder: (context, state) => CommentsPage(
              subject: CommentSubject.customer(int.parse(state.pathParameters['id']!)),
              // As above: whose notes these are, without a second request.
              ownerName: state.payload as String?,
            ),
          ),
          // «سجل المتابعة» — behind any of the three follow-up grants, as on the server.
          GoRoute(
            path: 'followups',
            redirect: (context, state) => sl<Session>().canAny(const [
              AppPermission.workCustomerFollowups,
              AppPermission.viewAllCustomerFollowups,
              AppPermission.manageCustomerFollowups,
            ])
                ? null
                : Routes.customer(int.parse(state.pathParameters['id']!)),
            builder: (context, state) => CustomerFollowupLogPage(
              customerId: int.parse(state.pathParameters['id']!),
              customerName: state.payload as String?,
            ),
          ),
          // Guarded here rather than only on the arm that opens it, so a deep link cannot walk
          // past the check — the API refuses too, and this is what stops the form 403ing in
          // front of somebody instead of never opening.
          GoRoute(
            path: Routes.newCustomerOrderPath,
            redirect: (context, state) =>
                sl<Session>().can(AppPermission.manageOrders)
                ? null
                : Routes.customer(int.parse(state.pathParameters['id']!)),
            builder: (context, state) => NewOrderPage(
              customerId: int.parse(state.pathParameters['id']!),
              // The customer the caller was looking at, so the form opens with their name in
              // place. Null on a cold deep link, where the screen fetches them.
              customer: state.payload as Customer?,
              // Opened from a bundle's «إضافة طلبية جديدة»: the orders are taken into it.
              bundleId: int.tryParse(state.uri.queryParameters['bundle'] ?? ''),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.activityLogPath,
        builder: (context, state) {
          final subject = AuditSubject.tryFromPath(
            state.pathParameters['type'],
          );
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          // A deep link is somebody else's text. An unknown model or a non-numeric id is a
          // polite screen, not a crash.
          return subject == null || id == null
              ? const _UnknownRecord()
              : ActivityLogPage(
                  subject: subject,
                  recordId: id,
                  title: state.payload as String?,
                );
        },
      ),
      GoRoute(
        path: Routes.pickLocation,
        builder: (context, state) =>
            PickLocationPage(initial: state.payload as LatLng?),
      ),
      // The catalogue itself, reached from the drawer since المخزن took its tab. Guarded on
      // the permission its every request needs, exactly as its drawer row is gated.
      GoRoute(
        path: Routes.products,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.viewProducts) ? null : Routes.home,
        builder: (context, state) => const ProductsPage(),
      ),
      GoRoute(
        path: Routes.addProduct,
        // The same courtesy as hiding the button, applied to the other way in: a deep link, a
        // notification tap or a stale back-stack entry must not open a two-screen form whose
        // only possible ending is a 403. Expressible only because `can()` answers synchronously
        // — a redirect cannot await.
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.manageProducts)
            ? null
            : Routes.products,
        builder: (context, state) => const ProductFormPage(),
      ),
      // Before `/products/:id` as well, so `:id` never captures «archive». Guarded on its own
      // grant, exactly as the button that opens it is.
      GoRoute(
        path: Routes.archivedProducts,
        redirect: (context, state) =>
            sl<Session>().can(AppPermission.archiveProducts) ? null : Routes.products,
        builder: (context, state) => const ArchivedProductsPage(),
      ),
      // After `/products/new`, and that ordering is load-bearing: go_router matches in
      // declaration order, so `:id` declared first would capture the literal `new` and
      // `int.parse('new')` would throw on the way into the detail screen.
      GoRoute(
        path: Routes.productDetailPath,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          // A deep link is somebody else's text. A non-numeric id is a polite screen, not a
          // crash.
          return id == null
              ? const _UnknownProduct()
              : ProductDetailPage(productId: id);
        },
        routes: [
          // Guarded on *reading* the catalogue, not on managing it: somebody who may see a
          // product may see its photographs. The three buttons inside are what `products.manage`
          // gates, and the API refuses either way.
          GoRoute(
            path: Routes.productImagesPath,
            redirect: (context, state) =>
                sl<Session>().can(AppPermission.viewProducts) ? null : Routes.home,
            builder: (context, state) => ProductImagesPage(
              productId: int.parse(state.pathParameters['id']!),
              // The name, so the bar can say whose photographs these are without a second
              // request. Null on a cold deep link, where the heading stands alone.
              productName: state.payload as String?,
            ),
          ),
          GoRoute(
            path: Routes.editProductPath,
            redirect: (context, state) =>
                sl<Session>().can(AppPermission.manageProducts)
                ? null
                : Routes.products,
            builder: (context, state) {
              // The product travels as `extra` so the form opens filled from the screen that
              // already had it. A deep link carries none, and rather than a blank form
              // pretending to be an edit — which would save an empty product over a real one —
              // it sends the reader to the product itself to open it from there.
              final product = state.payload as Product?;
              final id = int.tryParse(state.pathParameters['id'] ?? '');

              if (product != null) return ProductFormPage(product: product);

              return id == null
                  ? const _UnknownProduct()
                  : ProductDetailPage(productId: id);
            },
          ),
        ],
      ),
    ],
    // A cold deep link bypasses `initialLocation`, so it can reach a gated route before the
    // splash has filled the session — and an empty session refuses everything, which would
    // bounce the user to a shell with no name on it. Send them through the splash instead,
    // which fills the session and then routes.
    redirect: (context, state) {
      final at = state.matchedLocation;
      if (at == Routes.splash || at == Routes.login) return null;

      final session = sl<Session>();

      if (!session.isSignedIn) {
        final gate = sl<TokenStorage>().hasTokenInMemory ? Routes.splash : Routes.login;

        // على الويب يعود بعدها إلى ما فتحه — انظر [Routes.returningTo].
        return kIsWeb ? Routes.returningTo(gate, state.uri) : gate;
      }

      // **An investor never reaches the staff shell.** Placed after the sign-in check because a
      // cold deep link arrives with an empty session, which must go through the splash to be
      // filled first — asking this of an empty session would bounce everybody.
      //
      // Narrowed by «cannot read orders» rather than by a role name, so an administrator who
      // also happens to be an investor still gets the board he came for. And it catches the two
      // places that land on `/` — the splash and the login screen — so neither has to know.
      //
      // A courtesy, never a boundary: the boundary is `can:investor_portal.view` on the route
      // and the query behind it.
      if (session.isInvestor &&
          !session.can(AppPermission.viewOrders) &&
          at != Routes.investorPortal) {
        return Routes.investorPortal;
      }

      // **A designer lands on their queue rather than on a home screen of empty boxes.**
      //
      // Narrowed by «may accept design tickets and cannot read orders» rather than by a role
      // name, exactly as the investor above is: an administrator who also designs still gets the
      // board they came for, and a business that reshapes the «مصمم» role keeps this working.
      //
      // A courtesy, never a boundary: the boundary is `can:design_tickets.*` on the Laravel
      // routes and the narrowing in the query behind them.
      if (session.can(AppPermission.acceptDesignTickets) &&
          !session.can(AppPermission.viewOrders) &&
          at == Routes.home) {
        return Routes.designTickets;
      }

      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          'الصفحة غير موجودة\n${state.uri}',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

/// A `/logs/<a model nobody has>/…` link.
class _UnknownRecord extends StatelessWidget {
  const _UnknownRecord();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السجل')),
      body: const Center(child: Text('لا يوجد سجل لهذا النوع من السجلات')),
    );
  }
}

/// Curating roles is one job behind one permission, so all four of its routes ask the same
/// question. Written once here rather than four times inline — a guard that is *almost* the
/// same on one of four routes is the shape this file is trying not to have.
String? _requiresRoleManagement(BuildContext context, GoRouterState state) =>
    sl<Session>().can(AppPermission.manageRoles) ? null : Routes.home;

/// A `/roles/<something that is not a number>` link.
class _UnknownRole extends StatelessWidget {
  const _UnknownRole();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدور')),
      body: const Center(child: Text('رقم الدور غير صحيح')),
    );
  }
}

/// A `/cities/<something that is not a number>/regions` link.
/// A `/purchase-orders/<something that is not a number>` link.
/// A `/design-tickets/<something that is not a number>` link, or the form reached without a
/// customer — which a cold deep link always is.
class _UnknownDesignTicket extends StatelessWidget {
  const _UnknownDesignTicket();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تذكرة تصميم')),
      body: const Center(child: Text('تعذّر فتح هذه التذكرة')),
    );
  }
}

/// A `/shortages/<something that is not a number>` link.
class _UnknownShortage extends StatelessWidget {
  const _UnknownShortage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('النقص')),
      body: const Center(child: Text('رقم النقص غير صحيح')),
    );
  }
}

class _UnknownPurchaseOrder extends StatelessWidget {
  const _UnknownPurchaseOrder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أمر الشراء')),
      body: const Center(child: Text('رقم أمر الشراء غير صحيح')),
    );
  }
}

/// A `/vendors/<something that is not a number>` link.
class _UnknownVendor extends StatelessWidget {
  const _UnknownVendor();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المورد')),
      body: const Center(child: Text('رقم المورد غير صحيح')),
    );
  }
}

class _UnknownCity extends StatelessWidget {
  const _UnknownCity();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المناطق')),
      body: const Center(child: Text('رقم المدينة غير صحيح')),
    );
  }
}

/// An `/employees/<something that is not a number>` link, or an edit form reached without the
/// employee it is meant to edit — the second happens only on a pasted URL, since every button
/// that opens it hands the record over in `extra`.
class _UnknownEmployee extends StatelessWidget {
  const _UnknownEmployee();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الموظف')),
      body: const Center(child: Text('لم يُحدَّد الموظف')),
    );
  }
}

/// A `/warehouse/<something that is not a number>/…` link.
class _UnknownWarehouse extends StatelessWidget {
  const _UnknownWarehouse();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المخزن')),
      body: const Center(child: Text('رقم المخزن غير صحيح')),
    );
  }
}

/// A `/products/<something that is not a number>` link.
class _UnknownProduct extends StatelessWidget {
  const _UnknownProduct();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل المنتج')),
      body: const Center(child: Text('رقم المنتج غير صحيح')),
    );
  }
}

/// A `/customers/<something that is not a number>` link.
class _UnknownCustomer extends StatelessWidget {
  const _UnknownCustomer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل العميل')),
      body: const Center(child: Text('رقم العميل غير صحيح')),
    );
  }
}
