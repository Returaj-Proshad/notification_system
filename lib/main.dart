import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:notification/notification_service.dart';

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
  @override
  void initState() {
    _listen();
    super.initState();
  }

  void _listen() {
    NotificationService.onNotifications.stream.listen((event) {
      developer.log("$event");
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
            ElevatedButton(
              onPressed: () {
                NotificationService.showNotification(
                  title: "this is the first note",
                  body: "hre is the body",
                  payload: "returaj.com",
                );
              },
              child: Text("instant Notification"),
            ),
            ElevatedButton(onPressed: () {}, child: Text("delay Notification")),
          ],
        ),
      ),
    );
  }
}
