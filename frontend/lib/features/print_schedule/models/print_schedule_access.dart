import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';

/// Who may open the print schedule. The server's `print_schedule.read` ability is either
/// permission, so the app asks the same question.
extension PrintScheduleAccess on Session {
  bool get canReadPrintSchedule =>
      canAny(const [AppPermission.viewPrintSchedule, AppPermission.managePrintSchedule]);
}
