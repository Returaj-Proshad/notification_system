// models/notification_state_model.dart
import 'package:notification/models/timer_model.dart';

class NotificationStateModel {
  final int nextNotificationId;
  final List<int> scheduledIds;
  final List<TimerModel> activeTimers;

  const NotificationStateModel({
    this.nextNotificationId = 100,
    this.scheduledIds = const [],
    this.activeTimers = const [],
  });

  NotificationStateModel copyWith({
    int? nextNotificationId,
    List<int>? scheduledIds,
    List<TimerModel>? activeTimers,
  }) {
    return NotificationStateModel(
      nextNotificationId: nextNotificationId ?? this.nextNotificationId,
      scheduledIds: scheduledIds ?? this.scheduledIds,
      activeTimers: activeTimers ?? this.activeTimers,
    );
  }
}
