part of 'print_schedule_cubit.dart';

/// The schedule screen, as a closed set of shapes.
///
/// [PrintScheduleLoaded] carries `managing` and `saving` rather than there being a case for
/// each: a reorder under way must leave the list on screen. Both stay false until the write
/// side arrives. `tab` is here so a refresh leaves the reader on the list they were reading.
@freezed
sealed class PrintScheduleState with _$PrintScheduleState {
  const factory PrintScheduleState.loading() = PrintScheduleLoading;

  const factory PrintScheduleState.failure(Failure failure) = PrintScheduleFailure;

  /// There is no active schedule. Only the active read can say this; a schedule asked for by id
  /// that does not exist is a failure.
  const factory PrintScheduleState.empty() = PrintScheduleEmpty;

  const factory PrintScheduleState.loaded({
    required PrintSchedule schedule,
    @Default(<int>{}) Set<int> unfolded,
    @Default(PrintScheduleTab.inProgress) PrintScheduleTab tab,
    @Default(false) bool managing,
    @Default(false) bool saving,
  }) = PrintScheduleLoaded;
}
