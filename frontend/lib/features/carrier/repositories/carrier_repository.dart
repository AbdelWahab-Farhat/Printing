import 'dart:typed_data';

import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/carrier/models/carrier_money_sync.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/models/nawris_parcel.dart';
import 'package:dayaa/features/carrier/models/nawris_settlement.dart';
import 'package:dayaa/features/orders/models/order.dart';

/// Handing an order to the carrier, and the two ways of taking it back.
///
/// **The read-only monitoring surface is deliberately absent** — the event queue, the parcel
/// list, the conflict resolutions. No screen asks for them yet, and an interface that declares
/// methods nothing calls is a promise the app has not made.
abstract interface class CarrierRepository {
  /// `POST /carrier/orders/{id}/lodge` — creates the parcel with Nawris.
  ///
  /// **Does not change the order's status.** The order stays in «جاهزة» until Nawris reports a
  /// courier is holding it, and then their webhook moves it — see `NawrisStatusCode` case 4.
  /// A screen that advanced the status itself would be describing a journey nobody had started.
  Future<Either<Failure, NawrisParcel>> lodge(int orderId);

  /// `POST /carrier/parcels` — several orders of one customer, to one door, as one parcel.
  ///
  /// Moves no status, like [lodge]. Refused as a whole when any order does not fit, with the
  /// server's sentence naming it.
  Future<Either<Failure, NawrisParcel>> lodgeTogether(List<int> orderIds);

  /// `POST /carrier/orders/{id}/resend` — sends a returned parcel out again.
  ///
  /// **Answers a different parcel from the one that went out.** A second journey is a second
  /// parcel row: the first closes and keeps its history, and the new one carries its own code and
  /// its own COD — which may have changed, because a payment can be taken while the goods are
  /// back on the shelf. Null when there is nothing out to re-send.
  Future<Either<Failure, NawrisParcel?>> resend(int orderId);

  /// `POST /carrier/orders/{id}/delete-shipment` — deletes it at Nawris **and** here.
  ///
  /// **Null when there was nothing out**, which is an answer rather than a failure: pressing it
  /// twice is a person checking.
  Future<Either<Failure, NawrisParcel?>> deleteShipment(int orderId);

  /// `POST /carrier/orders/{id}/unlink` — drops our claim, speaking to nobody.
  ///
  /// For a parcel deleted in the Nawris portal: nothing reaches us when that happens, so our
  /// side goes on saying a parcel is out and the order cannot be sent again. Null carries the
  /// same meaning it does above.
  Future<Either<Failure, NawrisParcel?>> unlink(int orderId);

  /// `POST /carrier/orders/{id}/sync-money` — tells Nawris the order's money again.
  ///
  /// For the red line on the order: their last change was refused and the courier is still
  /// collecting the old amount. **A second refusal is an answer, not a failure** —
  /// [CarrierMoneySync.told] says which. Null when there is nothing out.
  Future<Either<Failure, CarrierMoneySync?>> syncMoney(int orderId);

  /// `POST /carrier/settlement-imports/preview` — قرار كل طلبية في تقرير النورس، بلا كتابة شيء.
  Future<Either<Failure, NawrisSettlementPreview>> previewSettlement({
    required String path,
    required String fileName,
  });

  /// `POST /carrier/settlement-imports` — يسوّي ما يصلح ويتخطّى الباقي.
  ///
  /// الملف نفسه يُرفع ثانية: الخادم يعيد الحكم تحت القفل، ويرفض بـ409 إن تغيّر شيء منذ المعاينة.
  Future<Either<Failure, NawrisSettlementImport>> importSettlement({
    required String path,
    required String fileName,
    required NawrisSettlementSubmission submission,
  });

  /// الدفعات السابقة، الأحدث أولاً.
  Future<Either<Failure, Paginated<NawrisSettlementImport>>> settlementImports({required int page});

  /// دفعة بأسطرها.
  Future<Either<Failure, NawrisSettlementImport>> settlementImport(int id);

  /// قالب الإدخال اليدوي.
  Future<Either<Failure, Uint8List>> settlementTemplate();

  /// Past runs of the geography sync, newest first. No report in the list.
  Future<Either<Failure, Paginated<NawrisGeographyRun>>> geographyRuns({required int page});

  /// One run with its report (null while it is still running).
  Future<Either<Failure, NawrisGeographyRun>> geographyRun(int id);

  /// `POST /carrier/geography/sync` starts a run and answers it, still running.
  ///
  /// A [dryRun] reports what it would change and writes nothing.
  Future<Either<Failure, NawrisGeographyRun>> syncGeography({required bool dryRun});

  /// Changes by [status]: `pending`, `applied` or `decided`. [perPage] is capped at 100 by the
  /// server; null leaves its default.
  Future<Either<Failure, Paginated<NawrisGeographyChange>>> geographyChanges({
    required String status,
    required int page,
    int? perPage,
  });

  /// Approves a change. [name] is the region name to create, for a new area only.
  Future<Either<Failure, NawrisGeographyChange>> approveGeographyChange(int id, {String? name});

  Future<Either<Failure, NawrisGeographyChange>> rejectGeographyChange(int id);

  /// Rejects every pending new-area suggestion of the city. Answers how many.
  Future<Either<Failure, int>> rejectNewAreas(int cityId);

  /// The orders not yet sent that use the city or region the change is about.
  Future<Either<Failure, Paginated<Order>>> geographyChangeOrders(int id, {required int page});
}
