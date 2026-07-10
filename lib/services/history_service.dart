import '../database/database_service.dart';

class HistoryService {
  static Future<void> log({
    required int taskId,
    required String action,
    required String reason,
  }) async {
    await DatabaseService.addHistory(
      taskId: taskId,
      action: action,
      reason: reason,
    );
  }
}