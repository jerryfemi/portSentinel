import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/discover_response.dart';
import 'api_client_provider.dart';

class DiscoveryNotifier extends AsyncNotifier<DiscoverResponse?> {
  @override
  FutureOr<DiscoverResponse?> build() {
    return null;
  }

  Future<void> discoverNetwork({String subnet = 'auto'}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(apiClientProvider);
      return await client.discover(subnet: subnet);
    });
  }
}

final discoveryProvider = AsyncNotifierProvider<DiscoveryNotifier, DiscoverResponse?>(
  DiscoveryNotifier.new,
);
