import 'dart:math';

class SurveyPoint {
  final double latitude;
  final double longitude;
  final double light; // lux
  final double acceleration; // magnitude
  final double magneticField; // magnitude
  final DateTime timestamp;

  SurveyPoint({
    required this.latitude,
    required this.longitude,
    required this.light,
    required this.acceleration,
    required this.magneticField,
    required this.timestamp,
  });

  // Chuyển đổi từ object sang Map để lưu thành JSON
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'light': light,
    'acceleration': acceleration,
    'magneticField': magneticField,
    'timestamp': timestamp.toIso8601String(),
  };

  // Tạo object từ Map (đọc từ JSON)
  factory SurveyPoint.fromJson(Map<String, dynamic> json) => SurveyPoint(
    latitude: json['latitude'],
    longitude: json['longitude'],
    light: json['light'],
    acceleration: json['acceleration'],
    magneticField: json['magneticField'],
    timestamp: DateTime.parse(json['timestamp']),
  );
}

// Hàm tiện ích để tính độ lớn vector
double calculateMagnitude(double x, double y, double z) {
  return sqrt(x * x + y * y + z * z);
}