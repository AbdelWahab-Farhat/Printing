// dartz exports an `Order` of its own (its ordering typeclass, which this app never
// uses). Hidden rather than prefixed, so the model keeps the name the domain calls it.
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/local_files.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:dayaa/features/orders/models/delivery_payer_change.dart';
import 'package:dayaa/features/orders/models/edited_order.dart';
import 'package:dayaa/features/orders/models/line_management.dart';
import 'package:dayaa/features/orders/models/line_shortage_entry.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_counts.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/models/order_ticket.dart';
import 'package:dayaa/features/orders/models/orders_sort.dart';
import 'package:dayaa/features/orders/models/production_cost_entry.dart';
import 'package:dayaa/features/orders/models/status_undo_plan.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/usecases/update_order_invoice.dart';
import 'package:dio/dio.dart';

/// Fulfils [OrderRepository] over HTTP.
///
/// The fact that the API spells the filter `status[]` and the body key `reason` never leaves
/// this file.
class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, Paginated<Order>>> orders({
    String? search,
    List<String> statuses = const <String>[],
    List<String> paymentStatuses = const <String>[],
    bool? isUrgent,
    bool? isCompensation,
    bool? readyMessageSent,
    bool? returnMessageSent,
    OrdersSort sort = OrdersSort.fallback,
    int? customerId,
    String? from,
    String? to,
    int page = 1,
    int perPage = 20,
    String? orderType,
    bool? isLate,
    bool? hasShortage,
  }) {
    return _pageFrom(
      OrderEndpoints.index,
      search: search,
      statuses: statuses,
      paymentStatuses: paymentStatuses,
      isUrgent: isUrgent,
      isCompensation: isCompensation,
      readyMessageSent: readyMessageSent,
      returnMessageSent: returnMessageSent,
      sort: sort,
      customerId: customerId,
      from: from,
      to: to,
      page: page,
      perPage: perPage,
      orderType: orderType,
      isLate: isLate,
      hasShortage: hasShortage,
    );
  }

  /// The same page from الأرشيف.
  ///
  /// Every argument forwarded untouched, which is the design rather than convenience: الأرشيف
  /// is the orders screen with a different source, so a filter that reached one list and not
  /// the other would make «نفس الفلاتر» a promise the screen quietly broke.
  @override
  Future<Either<Failure, Paginated<Order>>> archivedOrders({
    String? search,
    List<String> statuses = const <String>[],
    List<String> paymentStatuses = const <String>[],
    bool? isUrgent,
    bool? isCompensation,
    bool? readyMessageSent,
    bool? returnMessageSent,
    OrdersSort sort = OrdersSort.fallback,
    int? customerId,
    String? from,
    String? to,
    int page = 1,
    int perPage = 20,
  }) {
    return _pageFrom(
      OrderEndpoints.archive,
      search: search,
      statuses: statuses,
      paymentStatuses: paymentStatuses,
      isUrgent: isUrgent,
      isCompensation: isCompensation,
      readyMessageSent: readyMessageSent,
      returnMessageSent: returnMessageSent,
      sort: sort,
      customerId: customerId,
      from: from,
      to: to,
      page: page,
      perPage: perPage,
    );
  }

  /// One page of orders from [path] — the live list or the archive.
  ///
  /// **The query is written once for both**, so the two lists cannot drift apart in what they
  /// are able to ask. Two copies of this map is exactly how «المحذوفة المستعجلة» would have
  /// become unaskable without anybody noticing: the archive would simply return everything and
  /// the button would still look pressed.
  Future<Either<Failure, Paginated<Order>>> _pageFrom(
    String path, {
    required String? search,
    required List<String> statuses,
    required List<String> paymentStatuses,
    required bool? isUrgent,
    required bool? isCompensation,
    required bool? readyMessageSent,
    required bool? returnMessageSent,
    required OrdersSort sort,
    required int? customerId,
    required String? from,
    required String? to,
    required int page,
    required int perPage,
    String? orderType,
    bool? isLate,
    bool? hasShortage,
  }) {
    return safePaginatedRequest<Order>(
      () => _dio.get(
        path,
        queryParameters: <String, dynamic>{
          'page': page,
          'per_page': perPage,
          // Omitted rather than sent as null: a null in a query string becomes the literal
          // "null" and the API would filter on it.
          if (search != null && search.isNotEmpty) 'search': search,
          // Repeated, because the API takes a list: the filter sends one status, but a screen
          // opened on a fixed question may carry several.
          if (statuses.isNotEmpty) 'status': statuses,
          // Repeated for the same reason: «أرِني ما لم يُدفع» means unpaid *and* part-paid in
          // practice, and making somebody run the list twice is how a filter goes unused.
          if (paymentStatuses.isNotEmpty) 'payment_status': paymentStatuses,
          // `1`/`0` rather than `true`/`false`: a bool in a query string reaches PHP as the
          // word, and the server reads both — but the digits are what every other client of
          // this API sends and what its own docs say.
          if (isUrgent != null) 'urgent': isUrgent ? 1 : 0,
          // «طلبيات التعويض» — the same digits.
          if (isCompensation != null) 'is_compensation': isCompensation ? 1 : 0,
          // Same digits, same reason. And `0` here asks for the *queue* rather than for the
          // negation of the column — the server owns that difference, and this app deliberately
          // holds no copy of it. See ORDER-READY-MESSAGE.md §٥.
          if (readyMessageSent != null) 'is_ready_message_sent': readyMessageSent ? 1 : 0,
          // The return-side queue, sent the same way — ORDER-RETURN-MESSAGE.md §٣.
          if (returnMessageSent != null) 'is_return_message_sent': returnMessageSent ? 1 : 0,
          // Omitted while the list is in its default order, so the common request keeps the URL
          // it has always had — and so a server that predates the parameter answers it the same
          // way it always did.
          if (sort != OrdersSort.fallback) 'sort': sort.wire,
          // The null-aware element: same meaning as the `if` above it, and the form the
          // analyzer asks for when the condition is only a null check.
          'customer_id': ?customerId,
          // Plain days. The server turns each into the instants that day starts and ends *in
          // the shop's timezone*, which is why this sends a date and not a timestamp: a
          // boundary computed here would be computed in the phone's zone.
          'from': ?from,
          'to': ?to,
          // INSTANT-ORDERS-PLAN.md §13 and §4: a booking or a counter sale, and the counter
          // sales waiting past the late threshold.
          'order_type': ?orderType,
          if (isLate != null) 'late': isLate ? 1 : 0,
          // «طلبيات بها نواقص» — the home row's own filter, sent the same way.
          if (hasShortage != null) 'has_shortage': hasShortage ? 1 : 0,
        },
      ),
      parseItem: Order.fromJson,
    );
  }

  @override
  Future<Either<Failure, OrderCounts>> statusCounts({String? search, int? customerId}) =>
      _countsFrom(OrderEndpoints.summary, search: search, customerId: customerId);

  @override
  Future<Either<Failure, OrderCounts>> archivedStatusCounts({
    String? search,
    int? customerId,
  }) => _countsFrom(OrderEndpoints.archiveSummary, search: search, customerId: customerId);

  /// The numbers beside the filter, for whichever of the two lists asked.
  Future<Either<Failure, OrderCounts>> _countsFrom(
    String path, {
    required String? search,
    required int? customerId,
  }) {
    return safeRequest<OrderCounts>(
      () => _dio.get(
        path,
        queryParameters: <String, dynamic>{
          if (search != null && search.isNotEmpty) 'search': search,
          'customer_id': ?customerId,
        },
      ),
      parse: (data) => OrderCounts.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> order(int orderId) {
    return safeRequest<Order>(
      () => _dio.get(OrderEndpoints.show(orderId)),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, List<OrderTicket>>> orderTickets(int orderId) {
    return safeRequest<List<OrderTicket>>(
      () => _dio.get(OrderEndpoints.tickets(orderId)),
      parse: (data) => (data as List<dynamic>)
          .map((row) => OrderTicket.fromJson(row as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<Either<Failure, Order>> deleteOrder(int orderId) {
    return safeRequest<Order>(
      // The order comes back in the envelope's `data`, trashed — with `deleted_at` set and
      // without `available_transitions` or `progress`. Both lists read that row directly, which
      // is why this is not the one endpoint in the app whose answer is discarded.
      () => _dio.delete(OrderEndpoints.show(orderId)),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> restoreOrder(int orderId) {
    return safeRequest<Order>(
      // No body at all: there is nothing to choose. The order goes back exactly where it was,
      // and the one thing worth saying about it — that the stock is drawn again at today's cost
      // — was said in the confirmation before this was called.
      () => _dio.post(OrderEndpoints.restore(orderId)),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> create(NewOrder order) {
    return safeRequest<Order>(
      // `toJson` rather than a Map literal assembled here: the body nests the lines, and a
      // twenty-line literal reachable only through Dio is a shape no test can reach. As a model
      // it is a pure function — see `take_order_wire_test.dart`.
      () => _dio.post(OrderEndpoints.index, data: order.toJson()),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, EditedOrder>> updateInvoice(
    int orderId, {
    List<InvoiceLineUpdate>? lines,
    String? discount,
    int? cityId,
    int? regionId,
    ({String? number})? recipientPhone,
    String? additionalCost,
    AdditionalCostReason? additionalCostReason,
    String? additionalCostNote,
    bool? isUrgent,
    ({int? id})? vendor,
    bool confirmBundleResend = false,
  }) async {
    // `PUT` replaces the whole order, so the fields this screen does not touch have to be sent
    // back as they are — omitting `city_id` would be an instruction to clear the destination.
    // Read first rather than trusting a copy the screen has been holding: the order may have
    // moved while it was open, and the write should carry the current address, not a stale one.
    final current = await order(orderId);

    return current.fold(Left.new, (order) {
      // A move to a city whose regions are different: the old region belongs to the old city
      // and sending it on would be refused, correctly, as a region from somewhere else.
      final movedCity = cityId != null && cityId != order.cityId;
      final region = movedCity ? regionId : (regionId ?? order.regionId);

      return safeMetaRequest<EditedOrder>(
        () => _dio.put(
          OrderEndpoints.show(orderId),
          data: <String, dynamic>{
            'city_id': cityId ?? order.cityId,
            'region_id': ?region,
            'customer_shop_id': ?order.customerShopId,
            'design_source': order.designSource,
            'recipient_name': ?order.recipientName,
            // Absent means "leave it alone", so the order's own number goes back unchanged;
            // a record carrying null clears it, which the API reads from the key being missing.
            'recipient_phone': ?(recipientPhone == null
                ? order.recipientPhone
                : recipientPhone.number),
            'address_details': ?order.addressDetails,
            'notes': ?order.notes,
            // Read by no server from ORDER-DESIGN-FEE.md on — the fee has its own route. Still
            // sent, as the charged figure, because an older server writes whatever arrives here.
            'design_fee': order.invoiceFee,
            'discount': discount ?? order.discount,
            // **The three move as one.** An edit that says nothing about the charge sends the
            // order's own three fields back untouched — the server compares the *amount* and
            // lets an unchanged one through without the grant, which is what keeps a charged
            // order editable by everybody else. An edit that does set it sends all three,
            // because an amount with no reason is refused and a reason with no amount is a
            // category for money nobody is charging.
            'additional_cost': additionalCost ?? order.additionalCost,
            'additional_cost_reason': ?(additionalCost == null
                ? order.additionalCostReason?.wire
                : additionalCostReason?.wire),
            'additional_cost_note': ?(additionalCost == null
                ? order.additionalCostNote
                : additionalCostNote),
            'tracking_number': ?order.trackingNumber,
            // **Omitted when this edit is not about it**, unlike every field above: the server
            // reads a missing key as «اتركها كما هي», so the additional-cost sheet can write
            // without calming down an order it never asked about. Sending the order's own value
            // back would work too, but it would send a flag somebody else may have set in the
            // seconds since — and this is the one field on the order two people race over.
            'is_urgent': ?isUrgent,
            // Who is making it, echoed back like the address beside it. Absent means «no
            // vendor» here, not «leave it alone», and clearing it on a وسيط order makes the
            // server refuse the whole edit with «الطلبية الوسيطة تحتاج مورداً» — a message
            // about a field this screen never opened. Replaced only when this edit named one —
            // a «جديدة» order whose lines became all وسيط — or let one go.
            'vendor_id': ?(vendor == null ? order.vendorId : vendor.id),
            // Omitted entirely when this edit is not about the lines: `items` is the one field
            // whose absence means "leave them alone" rather than "clear them", which is what
            // lets an address be corrected on an order whose lines are already closed.
            if (lines != null) 'items': lines.map((line) => line.toJson()).toList(growable: false),
            // The yes to other orders of the bundle moving to «إعادة إرسال» with this address,
            // sent only once the clerk has given it. See [bundleResendCodesOf].
            if (confirmBundleResend) 'confirm_bundle_resend': true,
          },
        ),
        parse: (data, meta) => EditedOrder(
          order: Order.fromJson(data as Map<String, dynamic>),
          bundleSync: BundleSync.fromMeta(meta),
        ),
      );
    });
  }

  @override
  Future<Either<Failure, StatusUndoPlan>> previewStatusUndo(int orderId) {
    return safeRequest<StatusUndoPlan>(
      () async => _dio.get(OrderEndpoints.undoStatus(orderId)),
      parse: (data) => StatusUndoPlan.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> undoStatus(
    int orderId, {
    required String fromStatus,
    required String reason,
    required Map<String, Object> answers,
  }) {
    return safeRequest<Order>(
      () async => _dio.post(
        OrderEndpoints.undoStatus(orderId),
        data: <String, dynamic>{
          'from_status': fromStatus,
          'reason': reason,
          // Left out when nothing was asked: an empty JSON array and an empty object are the
          // same `[]` to PHP, and the request validates `answers` as an array.
          if (answers.isNotEmpty) 'answers': answers,
        },
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> changeStatus(
    int orderId, {
    required OrderStatus status,
    String? reason,
    Map<String, Object?> fields = const {},
  }) {
    final body = <String, dynamic>{
      'status': status.wire,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
      // Sent as the transition described them and no other way. An empty bag is left out
      // rather than sent as `{}`, so a move that asks for nothing looks exactly as it did
      // before any of this existed.
      if (fields.isNotEmpty) 'fields': fields,
    };

    return safeRequest<Order>(
      () async => _dio.post(
        OrderEndpoints.status(orderId),
        data: fields.values.whereType<PickedFile>().isEmpty ? body : await _multipart(body),
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  /// The same body, in the one format that can carry a file.
  ///
  /// **Only when a file is actually attached, which is the opposite of what the payments
  /// repository does** — and deliberately. That endpoint was new and always took a receipt, so
  /// one format cost nothing. This one has carried every move in the app since long before
  /// files existed on it, and switching all of them to multipart would put warehouse ids,
  /// design ids and quantities through a different encoding to buy tidiness in a branch that
  /// runs on two statuses. The JSON path below is the one every other move keeps.
  ///
  /// `FormData.fromMap` flattens the nested bag into `fields[key]`, which Laravel reads back as
  /// the same array — and the numbers arrive as strings, which `numeric` and `integer` accept.
  Future<FormData> _multipart(Map<String, dynamic> body) async {
    final fields = body['fields'] as Map<String, Object?>? ?? const {};

    return FormData.fromMap(<String, dynamic>{
      for (final entry in body.entries)
        if (entry.key != 'fields') entry.key: entry.value,
      'fields': <String, dynamic>{
        for (final entry in fields.entries)
          entry.key: switch (entry.value) {
            // `fromFile` streams from disk rather than holding the file in memory. The fallback
            // name claims no extension on purpose: the server sniffs the bytes and would record
            // a made-up `.pdf` as the original name of what might be a photograph.
            final PickedFile file => await LocalFiles.multipart(
              file.path,
              filename: file.name,
            ),
            // لا قيمةَ منطقية في multipart: Dio يكتب `true` كلمةً، وقاعدة `boolean` في Laravel
            // ترفضها. `1` و`0` هما ما تقرؤه نعم ولا — كما ترسل الدفعات `accept_overpayment`.
            final bool value => value ? '1' : '0',
            final value => value,
          },
      },
    });
  }

  @override
  Future<Either<Failure, Order>> manageLines(
    int orderId, {
    required Map<String, String> answers,
    required String version,
  }) {
    return safeRequest<Order>(
      () => _dio.put(
        OrderEndpoints.lines(orderId),
        data: {...nestedByKey(answers), 'version': version},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, LineEditPreview>> previewLines(
    int orderId, {
    required Map<String, String> answers,
    required String version,
  }) {
    return safeRequest<LineEditPreview>(
      () => _dio.post(
        OrderEndpoints.linesPreview(orderId),
        data: {...nestedByKey(answers), 'version': version},
      ),
      parse: (data) => LineEditPreview.fromJson(data as Map<String, dynamic>),
    );
  }

  /// `{'lines.12.quantity': '250'}` → `{'lines': {'12': {'quantity': '250'}}}`.
  ///
  /// **A key's dots are its path**, which is how the server reads a nested body and how it names
  /// a refusal — so a box is sent under exactly the key it was described with, and nothing here
  /// knows what a line is.
  static Map<String, dynamic> nestedByKey(Map<String, String> answers) {
    final body = <String, dynamic>{};

    for (final MapEntry(:key, :value) in answers.entries) {
      final path = key.split('.');
      var node = body;

      for (final segment in path.take(path.length - 1)) {
        node = (node[segment] ??= <String, dynamic>{}) as Map<String, dynamic>;
      }

      node[path.last] = value;
    }

    return body;
  }

  @override
  Future<Either<Failure, Order>> setShortages(
    int orderId, {
    required Map<int, LineShortageEntry> shortages,
  }) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.shortages(orderId),
        // Keys as strings, because that is what a JSON object has — and the nulls are sent
        // rather than stripped: an empty box is the gesture for «وصلت الكمية», and a payload
        // that dropped it would be able to record a shortage and never to clear one.
        //
        // **A cleared line travels as a bare null and a same-unit line as a bare number**, which
        // is the shape this endpoint has always taken; only a line with two figures sends the
        // object. The server accepts both, so nothing about the ordinary case changed shape.
        data: <String, dynamic>{
          'shortages': {
            for (final entry in shortages.entries)
              '${entry.key}': switch (entry.value) {
                LineShortageEntry(isNothing: true) => null,
                LineShortageEntry(warehouseQuantity: null, :final quantity) => quantity,
                LineShortageEntry(:final quantity, :final warehouseQuantity) => <String, dynamic>{
                  'quantity': quantity,
                  'warehouse_quantity': warehouseQuantity,
                },
              },
          },
        },
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> confirmReadyMessage(int orderId, {required bool sent}) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.readyMessage(orderId),
        data: <String, dynamic>{'sent': sent},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> confirmReturnMessage(int orderId, {required bool sent}) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.returnMessage(orderId),
        data: <String, dynamic>{'sent': sent},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> changeCompensation(
    int orderId, {
    required bool isCompensation,
    String? reason,
    String? note,
    int? originalId,
  }) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.compensation(orderId),
        data: <String, dynamic>{
          'is_compensation': isCompensation,
          if (isCompensation) 'compensation_reason': ?reason,
          if (isCompensation) 'compensation_note': ?note,
          if (isCompensation) 'compensates_order_id': ?originalId,
        },
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> setDesignFee(int orderId, {required String fee}) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.designFee(orderId),
        data: <String, dynamic>{'design_fee': fee},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> confirmVendorMessage(int orderId, {required bool sent}) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.vendorMessage(orderId),
        data: <String, dynamic>{'sent': sent},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, DeliveryPayerChange>> changeDeliveryPayer(int orderId, {required String paidBy}) {
    return safeMetaRequest<DeliveryPayerChange>(
      () => _dio.patch(
        OrderEndpoints.deliveryPayer(orderId),
        data: <String, dynamic>{'delivery_paid_by': paidBy},
      ),
      parse: (data, meta) => DeliveryPayerChange.fromJson(
        data as Map<String, dynamic>,
        bundleSync: BundleSync.fromMeta(meta),
      ),
    );
  }

  @override
  Future<Either<Failure, Order>> confirmDepositReceipt(int orderId, {required bool received}) {
    return safeRequest<Order>(
      () => _dio.patch(
        OrderEndpoints.depositReceipt(orderId),
        data: <String, dynamic>{'received': received},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, ProductionCostEntry>> recordScrapLoss(
    int orderId,
    int itemId, {
    required String quantity,
    required String notes,
  }) {
    return safeRequest<ProductionCostEntry>(
      () => _dio.post(
        OrderEndpoints.scrapItem(orderId, itemId),
        // The quantity travels as the decimal *string* it has been all the way from the box it
        // was typed into. The server's `numeric` rule takes one, and rounding it through a
        // double on the way out would be the one place in this app that did.
        data: <String, dynamic>{'quantity': quantity, 'notes': notes},
      ),
      // Parsed rather than discarded for one field: `amount` is what the spoiled bags cost,
      // read off the batches they came out of, and it is the only number in this exchange the
      // person who filled the form in does not already know.
      parse: (data) => ProductionCostEntry.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, Order>> recordVendorCost(
    int orderId,
    int itemId, {
    required String unitCost,
  }) {
    return safeRequest<Order>(
      () => _dio.post(
        OrderEndpoints.vendorCost(orderId, itemId),
        data: <String, dynamic>{'unit_cost': unitCost},
      ),
      parse: (data) => Order.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, void>> addDesign(int orderId, {required int customerDesignId}) {
    // The response is the version, not the order — and the screen wants the order, whose
    // `available_transitions` may have changed with it. So nothing is parsed here and the
    // caller re-reads.
    return safeRequest<void>(
      () => _dio.post(
        OrderEndpoints.designs(orderId),
        data: <String, dynamic>{'customer_design_id': customerDesignId},
      ),
      parse: (_) {},
    );
  }

  @override
  Future<Either<Failure, void>> reviewDesign(
    int orderId,
    int designId, {
    required bool isApproved,
    String? rejectionReason,
  }) {
    return safeRequest<void>(
      () => _dio.post(
        OrderEndpoints.reviewDesign(orderId, designId),
        data: <String, dynamic>{
          'status': isApproved ? 'approved' : 'rejected',
          if (rejectionReason != null && rejectionReason.isNotEmpty)
            'rejection_reason': rejectionReason,
        },
      ),
      parse: (_) {},
    );
  }

  @override
  Future<Either<Failure, void>> updateDesignColors(
    int orderId,
    int designId,
    List<PrintColor> colors,
  ) {
    // Like the two above, the response is the version and the screen re-reads the order.
    return safeRequest<void>(
      () => _dio.patch(
        OrderEndpoints.designColors(orderId, designId),
        // Always sent, empty included: the server asks for the key to be present, so an empty
        // list reads as «clear them» and an omission as a mistake.
        data: <String, dynamic>{'print_colors': PrintColor.listToJson(colors)},
      ),
      parse: (_) {},
    );
  }
}
