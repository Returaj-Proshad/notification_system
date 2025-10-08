import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:notification/notification_service.dart';
import 'package:notification/show_tapped_details.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int st = 0;
  @override
  void initState() {
    _listen();
    super.initState();
  }

  void _listen() {
    NotificationService.onNotifications.stream.listen((event) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ShowTappedDetails(payload: event ?? "N/A"),
        ),
      );
      developer.log("Notification payload: $event");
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
