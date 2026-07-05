import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/scan_response.dart';
import 'api_client_provider.dart';

final scanProvider = FutureProvider.autoDispose.family<ScanResponse, String>(
  (ref, targetIp) async {
    final client = ref.read(apiClientProvider);
    return await client.scan(targetIp);
  },
);
