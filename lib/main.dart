import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/scheduler_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start background scheduler
  await SchedulerEngine.instance.start();

  runApp(const LifeAutoPilotApp());
}

class LifeAutoPilotApp extends StatelessWidget {
  const LifeAutoPilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Auto-Pilot',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),

      home: const HomeScreen(),
    );
  }
}