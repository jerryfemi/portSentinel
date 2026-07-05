import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/discovery_provider.dart';
import '../widgets/radar_sweep.dart';
import '../widgets/device_card.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_colors.dart';
import '../widgets/grid_background.dart';

class DeviceListScreen extends ConsumerStatefulWidget {
  const DeviceListScreen({super.key});

  @override
  ConsumerState<DeviceListScreen> createState() => _DeviceListScreenState();
}

class _DeviceListScreenState extends ConsumerState<DeviceListScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger discovery when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(discoveryProvider.notifier).discoverNetwork();
    });
  }

  @override
  Widget build(BuildContext context) {
    final discoveryState = ref.watch(discoveryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discovered Devices'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: GridBackground(
        child: discoveryState.when(
          loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const RadarSweep(size: 250),
              const SizedBox(height: 32),
              Text(
                'Scanning Subnet...',
                style: AppTextStyles.technicalLarge,
              ),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppColors.riskCritical),
                const SizedBox(height: 24),
                Text(
                  error.toString(),
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    ref.read(discoveryProvider.notifier).discoverNetwork();
                  },
                  child: const Text('Retry Scan'),
                ),
              ],
            ),
          ),
        ),
        data: (data) {
          if (data == null || data.devicesFound.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 24),
                  Text(
                    'No devices found on the network.',
                    style: AppTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(discoveryProvider.notifier).discoverNetwork();
                    },
                    child: const Text('Scan Again'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: data.devicesFound.length,
            itemBuilder: (context, index) {
              final device = data.devicesFound[index];
              return DeviceCard(
                device: device,
                onTap: () {
                  context.go('/dashboard/${device.ip}');
                },
              );
            },
          );
        },
      ),
      ),
    );
  }
}
