import 'package:flutter/material.dart';
import 'screens/calendar_screen.dart';
import 'utils/notification_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notificationInitialized = await NotificationService.init();
  if (!notificationInitialized) {
    print('Warning: Notification service failed to initialize');
  }

  runApp(MyTaskCalendarApp());
}

class MyTaskCalendarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Task Calendar',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: CalendarScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
