import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/survey_point.dart';
import '../services/data_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final DataService _dataService = DataService();
  late Future<List<SurveyPoint>> _surveyPointsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _surveyPointsFuture = _dataService.readSurveyPoints();
    });
  }

  // Hàm chuyển giá trị sang màu sắc
  Color _getColorForValue(double value, double max, Color baseColor) {
    // Chuẩn hóa giá trị từ 0 đến 1
    final normalized = (value / max).clamp(0.0, 1.0);
    // Dùng opacity để thể hiện cường độ
    return baseColor.withOpacity(normalized);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bản đồ Dữ liệu 🗺️'),
      ),
      body: FutureBuilder<List<SurveyPoint>>(
        future: _surveyPointsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Chưa có dữ liệu nào được ghi.'));
          }

          final points = snapshot.data!;
          // Sắp xếp các điểm mới nhất lên đầu
          points.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return ListView.builder(
            itemCount: points.length,
            itemBuilder: (context, index) {
              final point = points[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thời gian: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(point.timestamp)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text('GPS: ${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}'),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildVisualIcon(Icons.wb_sunny, 'Ánh sáng', point.light, 40000.0, Colors.orange), // 40000 lux là trời nắng gắt
                          _buildVisualIcon(Icons.directions_run, 'Năng động', point.acceleration, 20.0, Colors.red), // Gia tốc > 2g là rất mạnh
                          _buildVisualIcon(Icons.compass_calibration, 'Từ trường', point.magneticField, 100.0, Colors.blue), // > 100μT là bất thường
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadData,
        tooltip: 'Tải lại dữ liệu',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildVisualIcon(IconData icon, String label, double value, double maxValue, Color color) {
    return Column(
      children: [
        Icon(icon, size: 30, color: _getColorForValue(value, maxValue, color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(value.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}