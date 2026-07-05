import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/home_screen.dart';
import 'screens/device_list_screen.dart';
import 'screens/vulnerability_dashboard_screen.dart';
import 'theme/app_theme.dart';

class PortSentinelApp extends StatelessWidget {
  PortSentinelApp({super.key});

  final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/devices',
        builder: (context, state) => const DeviceListScreen(),
      ),
      GoRoute(
        path: '/dashboard/:ip',
        builder: (context, state) {
          final ip = state.pathParameters['ip']!;
          return VulnerabilityDashboardScreen(targetIp: ip);
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PortSentinel',
      theme: AppTheme.darkTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
