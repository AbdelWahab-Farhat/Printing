// dartz exports an `Order` of its own — hidden, as in the repository.
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/orders/models/status_undo_plan.dart';
import 'package:dayaa/features/orders/models/status_undo_result.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';

/// What «تراجع عن الحالة» would do to an order, read before the dialog opens.
class PreviewStatusUndo {
  const PreviewStatusUndo(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, StatusUndoPlan>> call(int orderId) =>
      _repository.previewStatusUndo(orderId);
}

/// Takes an order one step back — out of any status, «تم التسوية» and «إلغاء تام» included.
///
/// **Not a status change**, and not through `ChangeOrderStatus`: the map only goes forward, and
/// the server reads the destination off the order's own timeline. The reason is required and
/// trimmed here like every note.
class UndoOrderStatus {
  const UndoOrderStatus(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, StatusUndoResult>> call(
    int orderId, {
    required String fromStatus,
    required String reason,
    Map<String, Object> answers = const {},
  }) => _repository.undoStatus(
    orderId,
    fromStatus: fromStatus,
    reason: reason.trim(),
    answers: answers,
  );
}
