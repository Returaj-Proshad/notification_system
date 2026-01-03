// providers/notification_state_provider.dart
import 'package:flutter_riverpod/legacy.dart';
import 'package:notification/models/notification_state_model.dart';
import 'package:notification/models/timer_model.dart';

final notificationStateProvider =
    StateNotifierProvider<NotificationState, NotificationStateModel>(
      (ref) => NotificationState(),
    );

class NotificationState extends StateNotifier<NotificationStateModel> {
  NotificationState() : super(const NotificationStateModel());

  int getNextNotificationId() {
    final currentId = state.nextNotificationId;
    state = state.copyWith(nextNotificationId: currentId + 1);
    return currentId;
  }

  void addScheduledId(int id) {
    state = state.copyWith(scheduledIds: [...state.scheduledIds, id]);
  }

  void removeScheduledId(int id) {
    state = state.copyWith(
      scheduledIds: state.scheduledIds.where((sId) => sId != id).toList(),
    );
  }

  void addActiveTimer(TimerModel timer) {
    state = state.copyWith(activeTimers: [...state.activeTimers, timer]);
  }

  void removeActiveTimer(int id) {
    state = state.copyWith(
      activeTimers:
          state.activeTimers.where((timer) => timer.id != id).toList(),
    );
  }

  void cancelAll() {
    state = state.copyWith(scheduledIds: [], activeTimers: []);
  }

  TimerModel? getTimerForId(int id) {
    try {
      return state.activeTimers.firstWhere((timer) => timer.id == id);
    } catch (e) {
      return null;
    }
  }
}
