import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'providers/timer_provider.dart';
import 'providers/today_provider.dart';
import 'providers/auth_provider.dart';
import 'services/auth_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init database before any DB access
  await DatabaseHelper().database;

  await AuthService().init();
  final authProvider = AuthProvider();
  await authProvider.tryAutoLogin();

  final todayProvider = TodayProvider();
  final timerProvider = TimerProvider();
  await todayProvider.init();
  await timerProvider.loadTodayTomatoCount();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: timerProvider),
        ChangeNotifierProvider.value(value: todayProvider),
      ],
      child: const LifeTrackerApp(),
    ),
  );
}
