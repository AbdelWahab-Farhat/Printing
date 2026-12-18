import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';

/// The closed schedules, newest first, a page at a time.
///
/// The server sends the rows with their frozen figures and no entries; search is not wired
/// because the endpoint takes no term.
class PastPrintSchedulesCubit extends PagedCubit<PrintSchedule> {
  PastPrintSchedulesCubit({required GetPastPrintSchedules getPast}) : _getPast = getPast;

  final GetPastPrintSchedules _getPast;

  @override
  Future<Either<Failure, Paginated<PrintSchedule>>> fetchPage({
    String? search,
    required int page,
  }) => _getPast(page: page);

  @override
  Object identityOf(PrintSchedule item) => item.id;
}
