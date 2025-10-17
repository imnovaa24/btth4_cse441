import 'dart:async';
import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:light/light.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/survey_point.dart';
import '../services/data_service.dart';

class SurveyScreen extends StatefulWidget {
  const SurveyScreen({Key? key}) : super(key: key);

  @override
  _SurveyScreenState createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  double _lightValue = 0;
  double _accelerationMagnitude = 0;
  double _magneticFieldMagnitude = 0;
  bool _isRecording = false;

  final DataService _dataService = DataService();
  late StreamSubscription<int> _lightSubscription;
  late StreamSubscription<AccelerometerEvent> _accelerometerSubscription;
  late StreamSubscription<MagnetometerEvent> _magnetometerSubscription;

  @override
  void initState() {
    super.initState();
    _startListeningToSensors();
  }

  void _startListeningToSensors() {
    // Cảm biến ánh sáng
    try {
      final Light light = Light();
      _lightSubscription = light.lightSensorStream.listen((luxValue) {
        setState(() {
          _lightValue = luxValue.toDouble();
        });
      });
    } on Exception catch (e) {
      print("Couldn't listen to light sensor: '$e'");
    }

    // Gia tốc kế
    _accelerometerSubscription = accelerometerEvents.listen((event) {
      setState(() {
        _accelerationMagnitude = calculateMagnitude(event.x, event.y, event.z);
      });
    });

    // Từ kế
    _magnetometerSubscription = magnetometerEvents.listen((event) {
      setState(() {
        _magneticFieldMagnitude = calculateMagnitude(event.x, event.y, event.z);
      });
    });
  }

  Future<void> _recordData() async {
    setState(() {
      _isRecording = true;
    });

    // 1. Xin quyền và lấy vị trí GPS
    var status = await Permission.location.request();
    if (status.isGranted) {
      Location location = Location();
      LocationData? locationData;
      try {
        locationData = await location.getLocation();
      } catch (e) {
        print("Error getting location: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lỗi: Không lấy được vị trí GPS!')),
        );
        setState(() { _isRecording = false; });
        return;
      }

      // 2. Gói dữ liệu
      final newPoint = SurveyPoint(
        latitude: locationData.latitude ?? 0.0,
        longitude: locationData.longitude ?? 0.0,
        light: _lightValue,
        acceleration: _accelerationMagnitude,
        magneticField: _magneticFieldMagnitude,
        timestamp: DateTime.now(),
      );

      // 3. Lưu vào file
      await _dataService.writeSurveyPoint(newPoint);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã ghi dữ liệu thành công! ✅')),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lỗi: Cần cấp quyền vị trí!')),
      );
    }
    setState(() { _isRecording = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trạm Khảo sát 🛰️'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.pushNamed(context, '/map');
            },
            tooltip: 'Xem Bản đồ Dữ liệu',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSensorCard('Cường độ Ánh sáng', _lightValue.toStringAsFixed(2), 'lux', Icons.wb_sunny),
            const SizedBox(height: 16),
            _buildSensorCard('Độ "Năng động"', _accelerationMagnitude.toStringAsFixed(2), 'm/s²', Icons.directions_run),
            const SizedBox(height: 16),
            _buildSensorCard('Cường độ Từ trường', _magneticFieldMagnitude.toStringAsFixed(2), 'μT', Icons.compass_calibration),
            const Spacer(),
            ElevatedButton.icon(
              icon: _isRecording ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white,)) : const Icon(Icons.save),
              label: const Text('Ghi Dữ liệu tại Điểm này'),
              onPressed: _isRecording ? null : _recordData,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorCard(String title, String value, String unit, IconData icon) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text('$value $unit', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _lightSubscription.cancel();
    _accelerometerSubscription.cancel();
    _magnetometerSubscription.cancel();
    super.dispose();
  }
}