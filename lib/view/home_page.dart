import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notification/services/notification_service.dart';
import 'package:notification/view/show_tapped_details.dart';
import 'package:notification/models/timer_model.dart';
import 'package:notification/widgets/timer_card.dart';

class HomePage extends StatefulWidget {
  final NotificationAppLaunchDetails? launchDetails;

  const HomePage({super.key, this.launchDetails});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _nextNotificationId = 100;
  List<int> _scheduledIds = [];
  final List<TimerModel> _activeTimers = [];

  @override
  void initState() {
    _listen();
    _handleInitialNotification();
    _loadScheduledNotifications();
    super.initState();
  }

  void _loadScheduledNotifications() async {
    final pending = await NotificationService.getPendingNotifications();
    setState(() {
      _scheduledIds = pending.map((n) => n.id).toList();
    });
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

  int _getNextNotificationId() {
    return _nextNotificationId++;
  }

  void _startTimerForNotification(int id, int duration, String title) {
    final timerModel = TimerModel(id: id, totalSeconds: duration, title: title);

    setState(() {
      _activeTimers.add(timerModel);
    });

    timerModel.startTimer(
      onTick: (remainingSeconds) {
        setState(() {});
      },
      onComplete: () {
        setState(() {
          _activeTimers.removeWhere((timer) => timer.id == id);
          _scheduledIds.remove(id);
        });
        developer.log("Timer completed for notification #$id");
      },
    );
  }

  Future<void> _cancelSelectedNotification(int id) async {
    await NotificationService.cancelNotification(id);

    // Cancel the timer
    final timer = _activeTimers.firstWhere(
      (timer) => timer.id == id,
      orElse: () => TimerModel(id: -1, totalSeconds: 0, title: ''),
    );
    timer.cancelTimer();

    setState(() {
      _scheduledIds.remove(id);
      _activeTimers.removeWhere((timer) => timer.id == id);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Cancelled notification #$id')));
  }

  Future<void> _cancelAllNotifications() async {
    await NotificationService.cancelAllNotifications();

    // Cancel all timers
    for (final timer in _activeTimers) {
      timer.cancelTimer();
    }

    setState(() {
      _scheduledIds.clear();
      _activeTimers.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications cancelled')),
    );
  }

  TimerModel? _getTimerForId(int id) {
    try {
      return _activeTimers.firstWhere((timer) => timer.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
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
              if (_activeTimers.isNotEmpty) ...[
                Text(
                  "Active Timers:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                ..._activeTimers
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
                  final id = _getNextNotificationId();
                  final duration = 12;

                  NotificationService.showScheduledNotification(
                    id: id,
                    title: "Scheduled Notification #$id",
                    body: "This appears after $duration seconds",
                    payload: "scheduled_payload_$id",
                    secondsFromNow: duration,
                  );

                  setState(() {
                    _scheduledIds.add(id);
                  });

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
                  final id = _getNextNotificationId();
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

                  setState(() {
                    _scheduledIds.add(id);
                  });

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
                  final id = _getNextNotificationId();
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

                  setState(() {
                    _scheduledIds.add(id);
                  });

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
                    _scheduledIds.isEmpty ? null : _cancelAllNotifications,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  "Cancel All Notifications (${_scheduledIds.length})",
                ),
              ),

              SizedBox(height: 20),

              // Scheduled Notifications List
              if (_scheduledIds.isNotEmpty) ...[
                Text(
                  "Scheduled Notifications:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                ..._scheduledIds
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
    final timer = _getTimerForId(id);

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
    for (final timer in _activeTimers) {
      timer.cancelTimer();
    }
    super.dispose();
  }
}
