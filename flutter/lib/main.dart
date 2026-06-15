import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';
import 'screens/home_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/course_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/return_screen.dart';

void main() => runApp(const TimeSafeApp());

class TimeSafeApp extends StatelessWidget {
  const TimeSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '타임-세이프 로컬 투어 플래너',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // 모든 라우트를 모바일 폭(480px)으로 가운데 정렬(웹앱 대응).
      builder: (context, child) => MobileShell(child: child ?? const SizedBox()),
      initialRoute: HomeScreen.route,
      routes: {
        HomeScreen.route: (_) => const HomeScreen(),
        SetupScreen.route: (_) => const SetupScreen(),
        CourseScreen.route: (_) => const CourseScreen(),
        DetailScreen.route: (_) => const DetailScreen(),
        ReturnScreen.route: (_) => const ReturnScreen(),
      },
    );
  }
}
