import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notification/view/home_page.dart';
import 'package:notification/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications and check if app was launched by notification
  final NotificationAppLaunchDetails? launchDetails =
      await NotificationService.initialize();

  runApp(ProviderScope(child: MyApp(launchDetails: launchDetails)));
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
