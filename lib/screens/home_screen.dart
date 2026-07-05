import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/grid_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PortSentinel')),
      body: GridBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Network Vulnerability Scanner',
                style: TextStyle(
                  fontSize: 18,
                ), // We'll use theme later, placeholder for now
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  context.go('/devices');
                },
                child: const Text('Scan Network'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  // In a real app, this might open a dialog to enter an IP, then go to /dashboard/:ip
                  // For now, we'll just navigate to a dummy IP for testing the routing
                  context.go('/dashboard/192.168.1.1');
                },
                child: const Text('Manual IP Scan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
