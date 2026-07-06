import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/grid_background.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/push_to_scan_button.dart';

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
              PushToScanButton(
                onPressed: () => context.go('/devices'),
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  // In a real app, this might open a dialog to enter an IP, then go to /dashboard/:ip
                  context.go('/dashboard/192.168.1.1');
                },
                child: Text('Manual IP Scan', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
