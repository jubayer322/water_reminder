import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final notifications = FlutterLocalNotificationsPlugin();
const details = NotificationDetails(
  android: AndroidNotificationDetails(
    'water',
    'Water reminder',
    importance: Importance.high,
    priority: Priority.high,
  ),
);

Future<void> scheduleHourly() async {
  if (kIsWeb) return;
  await notifications.periodicallyShow(
    id: 0,
    title: 'Water Reminder 💧',
    body: 'Time to drink a glass of water',
    repeatInterval: RepeatInterval.hourly,
    notificationDetails: details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await scheduleHourly();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Reminder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF00677F)),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const goal = 8;
  int glasses = 0;

  void addGlass() {
    setState(() => glasses++);
    scheduleHourly(); // count one hour again from now
  }

  @override
  Widget build(BuildContext context) {
    final level = (glasses / goal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Reminder'),
        actions: [
          IconButton(
            tooltip: 'Test notification',
            icon: const Icon(Icons.notifications),
            onPressed: () {
              if (kIsWeb) return;
              notifications.show(
                id: 1,
                title: 'Test',
                body: 'Notifications are working',
                notificationDetails: details,
              );
            },
          ),
          IconButton(
            tooltip: 'Reset',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => glasses = 0),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 240,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF00677F), width: 4),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                height: 232 * level,
                decoration: const BoxDecoration(
                  color: Color(0xFF4FC3E8),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '$glasses of $goal glasses',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (glasses >= goal) const Text('Daily goal reached!'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addGlass,
        icon: const Icon(Icons.local_drink),
        label: const Text('Add a glass'),
      ),
    );
  }
}
