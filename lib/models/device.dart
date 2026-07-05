class Device {
  final String ip;
  final String hostname;
  final String status;

  Device({required this.ip, required this.hostname, required this.status});

  factory Device.fromJson(Map<String, dynamic> json) => Device(
    ip: json['ip'],
    hostname: json['hostname'],
    status: json['status'],
  );
}
