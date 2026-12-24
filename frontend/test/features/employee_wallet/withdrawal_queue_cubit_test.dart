import 'dart:async';
import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_queue_cubit.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'withdrawal_support.dart';

/// A queue longer than one page: whoever waits is reached, however many are answered on the way.
///
/// Arrange - Act - Assert throughout.
void main() {
  const perPage = 20;

  late MockRequests requests;
  late WithdrawalQueueCubit queue;

  /// The ids still waiting on the server, oldest first.
  late List<int> waitingIds;

  WithdrawalRequest request(int id) => waiting.copyWith(id: id, userId: id);

  Right<Failure, Paginated<WithdrawalRequest>> page(int number) {
    final from = math.min((number - 1) * perPage, waitingIds.length);

    return Right(
      Paginated(
        items: [for (final id in waitingIds.skip(from).take(perPage)) request(id)],
        meta: PageMeta(
          currentPage: number,
          perPage: perPage,
          lastPage: math.max(1, (waitingIds.length / perPage).ceil()),
          total: waitingIds.length,
        ),
        extraMeta: {'pending_count': waitingIds.length},
      ),
    );
  }

  List<int> shown() => switch (queue.state) {
    PagedLoaded(:final page) => [for (final request in page.items) request.id],
    _ => fail('the queue is not on screen'),
  };

  /// Paid on the server, then told to the list, as the sheet does.
  void settle(int id) {
    waitingIds.remove(id);
    queue.settle(request(id).copyWith(status: 'approved', canDecide: false));
  }

  setUpAll(registerWithdrawalFallbacks);

  setUp(() async {
    waitingIds = [for (var id = 1; id <= 45; id++) id];
    requests = MockRequests();
    when(
      () => requests.queue(
        page: any(named: 'page'),
        filter: any(named: 'filter'),
        search: any(named: 'search'),
      ),
    ).thenAnswer((call) async => page(call.namedArguments[#page] as int));
    queue = WithdrawalQueueCubit(getQueue: GetWithdrawalQueue(requests));
    await queue.load();
  });

  tearDown(() => queue.close());

  test('after some are answered, scrolling on skips nobody', () async {
    // Act
    for (var id = 1; id <= 5; id++) {
      settle(id);
      await pumpEventQueue();
    }
    await queue.loadMore();
    await queue.loadMore();

    // Assert
    expect(shown(), [for (var id = 6; id <= 45; id++) id]);
    expect(queue.pendingCount, 40);
  });

  test('answering a whole page brings the next ones, and never an empty list', () async {
    // Act and assert
    for (var id = 1; id <= 25; id++) {
      settle(id);
      await pumpEventQueue();

      expect(shown().first, id + 1);
      expect(shown(), hasLength(math.min(perPage, 45 - id)));
    }
  });

  test('a request paid while the next page is on its way stays gone', () async {
    // Arrange — the page was read before the payment.
    final answer = Completer<Either<Failure, Paginated<WithdrawalRequest>>>();
    final before = page(1);
    settle(1);
    await pumpEventQueue();
    when(
      () => requests.queue(
        page: any(named: 'page'),
        filter: any(named: 'filter'),
        search: any(named: 'search'),
      ),
    ).thenAnswer((_) => answer.future);
    settle(2);
    await pumpEventQueue();

    // Act
    settle(3);
    answer.complete(before);
    await pumpEventQueue();

    // Assert
    expect(shown().take(3), [4, 5, 6]);
    expect(shown().toSet().intersection({1, 2, 3}), isEmpty);
  });

  test('the last page asks for nothing more', () async {
    // Arrange
    waitingIds = [1, 2, 3];
    await queue.refresh();
    clearInteractions(requests);

    // Act
    settle(1);
    await pumpEventQueue();

    // Assert
    expect(shown(), [2, 3]);
    verifyNever(
      () => requests.queue(
        page: any(named: 'page'),
        filter: any(named: 'filter'),
        search: any(named: 'search'),
      ),
    );
  });
}
