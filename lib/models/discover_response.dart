import 'device.dart';

class DiscoverResponse {
  final String subnet;
  final String status;
  final double scanDurationSeconds;
  final List<Device> devicesFound;

  DiscoverResponse({
    required this.subnet,
    required this.status,
    required this.scanDurationSeconds,
    required this.devicesFound,
  });

  factory DiscoverResponse.fromJson(Map<String, dynamic> json) => DiscoverResponse(
    subnet: json['subnet'],
    status: json['status'],
    scanDurationSeconds: (json['scan_duration_seconds'] as num).toDouble(),
    devicesFound: (json['devices_found'] as List)
        .map((d) => Device.fromJson(d))
        .toList(),
  );
}
