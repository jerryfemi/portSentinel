import 'vulnerability.dart';

class ScanResponse {
  final String targetIp;
  final String status;
  final double scanDurationSeconds;
  final List<Vulnerability> vulnerabilitiesFound;

  ScanResponse({
    required this.targetIp,
    required this.status,
    required this.scanDurationSeconds,
    required this.vulnerabilitiesFound,
  });

  factory ScanResponse.fromJson(Map<String, dynamic> json) => ScanResponse(
    targetIp: json['target_ip'],
    status: json['status'],
    scanDurationSeconds: (json['scan_duration_seconds'] as num).toDouble(),
    vulnerabilitiesFound: (json['vulnerabilities_found'] as List)
        .map((v) => Vulnerability.fromJson(v))
        .toList(),
  );
}
