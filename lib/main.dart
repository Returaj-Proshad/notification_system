import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notification/notification_service.dart';
import 'package:notification/show_tapped_details.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize notifications and check if app was launched by notification
  final NotificationAppLaunchDetails? launchDetails =
      await NotificationService.initialize();
  runApp(MyApp(launchDetails: launchDetails));
}

class MyApp extends StatelessWidget {
  final NotificationAppLaunchDetails? launchDetails;

  const MyApp({super.key, this.launchDetails});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomePage(launchDetails: launchDetails),
    );
  }
}

class HomePage extends StatefulWidget {
  final NotificationAppLaunchDetails? launchDetails;

  const HomePage({super.key, this.launchDetails});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int st = 0;
  @override
  void initState() {
    _listen();
    _handleInitialNotification();
    super.initState();
  }

  void _handleInitialNotification() {
    // Check if app was launched by notification tap
    if (widget.launchDetails?.didNotificationLaunchApp ?? false) {
      final String? payload =
          widget.launchDetails?.notificationResponse?.payload;
      if (payload != null) {
        // Add delay to ensure context is available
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

  void startCount(int duration) {
    st = 0;
    Timer.periodic(Duration(seconds: 1), (timer) {
      if (st >= duration) {
        timer.cancel();
        return;
      }
      setState(() {
        st++;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("$st", style: TextStyle(color: Colors.black, fontSize: 50)),
            SizedBox(height: 20),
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
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                NotificationService.showScheduledNotification(
                  title: "Scheduled Notification",
                  body: "This appears after 12 seconds",
                  payload: "scheduled_payload",
                  secondsFromNow: 12,
                );
                startCount(12);
                developer.log("Scheduled notification for 12 seconds from now");
              },
              child: Text("Schedule in 12 seconds"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final scheduleDate = DateTime.now().add(Duration(seconds: 15));
                NotificationService.showScheduledNotificationWithDateTime(
                  title: "Scheduled Notification",
                  body: "This appears after 15 seconds",
                  payload: "scheduled_payload",
                  scheduleDate: scheduleDate,
                );

                startCount(15);
                developer.log("Scheduled notification for 15 seconds from now");
              },
              child: Text("Schedule in 15 seconds"),
            ),
          ],
        ),
      ),
    );
  }
}
