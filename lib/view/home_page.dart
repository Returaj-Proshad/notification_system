// view/home_page.dart
import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notification/services/notification_service.dart';
import 'package:notification/state/notification_state_notifier.dart';
import 'package:notification/view/show_tapped_details.dart';
import 'package:notification/models/timer_model.dart';
import 'package:notification/widgets/timer_card.dart';

class HomePage extends ConsumerStatefulWidget {
  final NotificationAppLaunchDetails? launchDetails;

  const HomePage({super.key, this.launchDetails});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    _listen();
    _handleInitialNotification();
    _loadScheduledNotifications();
    super.initState();
  }

  void _loadScheduledNotifications() async {
    final pending = await NotificationService.getPendingNotifications();
    final notifier = ref.read(notificationStateProvider.notifier);

    for (final notification in pending) {
      notifier.addScheduledId(notification.id);
    }
  }

  void _handleInitialNotification() {
    if (widget.launchDetails?.didNotificationLaunchApp ?? false) {
      final String? payload =
          widget.launchDetails?.notificationResponse?.payload;
      if (payload != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ShowTappedDetails(payload: payload),
            ),
          );
        });
      }
    }
  }

  void _listen() {
    NotificationService.onNotifications.stream.listen((event) {
      if (event != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ShowTappedDetails(payload: event),
          ),
        );
        developer.log("Notification payload: $event");
      }
    });
  }

  void _startTimerForNotification(int id, int duration, String title) {
    final notifier = ref.read(notificationStateProvider.notifier);
    final timerModel = TimerModel(id: id, totalSeconds: duration, title: title);

    notifier.addActiveTimer(timerModel);

    timerModel.startTimer(
      onTick: (remainingSeconds) {
        // Trigger UI update by reading the state
        ref.read(notificationStateProvider);
      },
      onComplete: () {
        notifier.removeActiveTimer(id);
        notifier.removeScheduledId(id);
        developer.log("Timer completed for notification #$id");
      },
    );
  }

  Future<void> _cancelSelectedNotification(int id) async {
    await NotificationService.cancelNotification(id);

    final notifier = ref.read(notificationStateProvider.notifier);

    // Cancel the timer
    final timer = notifier.getTimerForId(id);
    timer?.cancelTimer();

    notifier.removeScheduledId(id);
    notifier.removeActiveTimer(id);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Cancelled notification #$id')));
  }

  Future<void> _cancelAllNotifications() async {
    await NotificationService.cancelAllNotifications();

    final notifier = ref.read(notificationStateProvider.notifier);
    final state = ref.read(notificationStateProvider);

    // Cancel all timers
    for (final timer in state.activeTimers) {
      timer.cancelTimer();
    }

    notifier.cancelAll();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications cancelled')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notificationState = ref.watch(notificationStateProvider);
    final notifier = ref.read(notificationStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Notification Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Active Timers Section
              if (notificationState.activeTimers.isNotEmpty) ...[
                Text(
                  "Active Timers:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                ...notificationState.activeTimers
                    .map((timer) => TimerCard(timer: timer))
                    .toList(),
                SizedBox(height: 30),
                Divider(),
                SizedBox(height: 20),
              ],

              // Notification Buttons
              ElevatedButton(
                onPressed: () {
                  NotificationService.showNotification(
                    title: "Instant Notification",
                    body: "This appears immediately",
                    payload: "instant_payload",
                  );
                },
                child: Text("Instant Notification"),
              ),
              SizedBox(height: 15),

              // Schedule 12 seconds
              ElevatedButton(
                onPressed: () {
                  final id = notifier.getNextNotificationId();
                  final duration = 12;

                  NotificationService.showScheduledNotification(
                    id: id,
                    title: "Scheduled Notification #$id",
                    body: "This appears after $duration seconds",
                    payload: "scheduled_payload_$id",
                    secondsFromNow: duration,
                  );

                  notifier.addScheduledId(id);
                  _startTimerForNotification(id, duration, "12s Notification");
                  developer.log(
                    "Scheduled notification #$id for $duration seconds",
                  );
                },
                child: Text("Schedule in 12 seconds"),
              ),
              SizedBox(height: 15),

              // Schedule 15 seconds
              ElevatedButton(
                onPressed: () {
                  final id = notifier.getNextNotificationId();
                  final duration = 15;
                  final scheduleDate = DateTime.now().add(
                    Duration(seconds: duration),
                  );

                  NotificationService.showScheduledNotificationWithDateTime(
                    id: id,
                    title: "Scheduled Notification #$id",
                    body: "This appears after $duration seconds",
                    payload: "scheduled_payload_$id",
                    scheduleDate: scheduleDate,
                  );

                  notifier.addScheduledId(id);
                  _startTimerForNotification(id, duration, "15s Notification");
                  developer.log(
                    "Scheduled notification #$id for $duration seconds",
                  );
                },
                child: Text("Schedule in 15 seconds"),
              ),

              SizedBox(height: 30),
              Divider(),
              SizedBox(height: 20),

              // Schedule 30 seconds (Additional example)
              ElevatedButton(
                onPressed: () {
                  final id = notifier.getNextNotificationId();
                  final duration = 30;
                  final scheduleDate = DateTime.now().add(
                    Duration(seconds: duration),
                  );

                  NotificationService.showScheduledNotificationWithDateTime(
                    id: id,
                    title: "Scheduled Notification #$id",
                    body: "This appears after $duration seconds",
                    payload: "scheduled_payload_$id",
                    scheduleDate: scheduleDate,
                  );

                  notifier.addScheduledId(id);
                  _startTimerForNotification(id, duration, "30s Notification");
                  developer.log(
                    "Scheduled notification #$id for $duration seconds",
                  );
                },
                child: Text("Schedule in 30 seconds"),
              ),

              SizedBox(height: 30),
              Divider(),
              SizedBox(height: 20),

              // Cancel All Notifications
              ElevatedButton(
                onPressed:
                    notificationState.scheduledIds.isEmpty
                        ? null
                        : _cancelAllNotifications,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  "Cancel All Notifications (${notificationState.scheduledIds.length})",
                ),
              ),

              SizedBox(height: 20),

              // Scheduled Notifications List
              if (notificationState.scheduledIds.isNotEmpty) ...[
                Text(
                  "Scheduled Notifications:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                ...notificationState.scheduledIds
                    .map((id) => _buildNotificationCard(id))
                    .toList(),
              ] else ...[
                Text(
                  "No scheduled notifications",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(int id) {
    final notifier = ref.read(notificationStateProvider.notifier);
    final timer = notifier.getTimerForId(id);

    return Card(
      margin: EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        title: Text("Notification #$id"),
        subtitle:
            timer != null
                ? Text("Time remaining: ${timer.formattedTime}")
                : Text("Tap to cancel this notification"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (timer != null) ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  timer.formattedTime,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ),
              SizedBox(width: 8),
            ],
            IconButton(
              icon: Icon(Icons.cancel, color: Colors.red),
              onPressed: () => _cancelSelectedNotification(id),
            ),
          ],
        ),
        onTap: () => _cancelSelectedNotification(id),
      ),
    );
  }

  @override
  void dispose() {
    // Cancel all timers when widget is disposed
    final state = ref.read(notificationStateProvider);
    for (final timer in state.activeTimers) {
      timer.cancelTimer();
    }
    super.dispose();
  }
}
