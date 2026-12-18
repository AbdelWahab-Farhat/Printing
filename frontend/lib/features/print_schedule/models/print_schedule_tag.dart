import 'package:freezed_annotation/freezed_annotation.dart';

part 'print_schedule_tag.freezed.dart';
part 'print_schedule_tag.g.dart';

/// Where an order sits in the active print schedule — enough for a chip, not the schedule.
///
/// The server attaches it only to orders in the **active** schedule, so an order that is in a
/// closed one (or none) carries null.
@freezed
abstract class PrintScheduleTag with _$PrintScheduleTag {
  const factory PrintScheduleTag({required int id, required int number, required int position}) =
      _PrintScheduleTag;

  const PrintScheduleTag._();

  factory PrintScheduleTag.fromJson(Map<String, dynamic> json) => _$PrintScheduleTagFromJson(json);

  /// The number as it is said out loud: `024`.
  String get displayNumber => number.toString().padLeft(3, '0');
}
