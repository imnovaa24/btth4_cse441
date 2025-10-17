import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Lăn Bi',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const BalanceGameScreen(),
    );
  }
}

class BalanceGameScreen extends StatefulWidget {
  const BalanceGameScreen({Key? key}) : super(key: key);

  @override
  _BalanceGameScreenState createState() => _BalanceGameScreenState();
}

class _BalanceGameScreenState extends State<BalanceGameScreen> {
  // Biến vị trí
  double ballX = 0, ballY = 0;
  double targetX = 150, targetY = 300;

  // Biến kích thước
  final double ballSize = 50.0;
  final double targetSize = 50.0;

  // Biến lưu kích thước màn hình
  double screenWidth = 0, screenHeight = 0;
  bool _isInitialized = false;

  // Biến cảm biến
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final Random _random = Random();
  bool _gameWon = false;

  @override
  void initState() {
    super.initState();
    _startListeningToSensor();
  }

  void _startListeningToSensor() {
    _accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      // Không cập nhật nếu game chưa sẵn sàng hoặc đã thắng
      if (!_isInitialized || _gameWon) return;

      setState(() {
        // Cập nhật tọa độ X và Y của quả bi
        // Hệ số 2.0 để điều chỉnh độ nhạy (giới hạn tốc độ)
        double sensitivity = 2.0;

        // Dấu cộng/trừ tùy thuộc vào cách bạn cầm điện thoại,
        // nhưng logic này (theo gợi ý của đề) hoạt động tốt:
        // event.x: Nghiêng trái/phải
        // event.y: Nghiêng trước/sau
        ballX += event.x * sensitivity;
        ballY -= event.y * sensitivity;

        // Giới hạn quả bi không đi ra ngoài màn hình
        ballX = ballX.clamp(0, screenWidth - ballSize);
        ballY = ballY.clamp(0, screenHeight - ballSize);

        // Kiểm tra điều kiện thắng
        _checkWinCondition();
      });
    });
  }

  void _checkWinCondition() {
    // Tính toán tâm của quả bi và đích
    double ballCenterX = ballX + ballSize / 2;
    double ballCenterY = ballY + ballSize / 2;
    double targetCenterX = targetX + targetSize / 2;
    double targetCenterY = targetY + targetSize / 2;

    // Tính khoảng cách giữa hai tâm
    double distance = sqrt(pow(ballCenterX - targetCenterX, 2) + pow(ballCenterY - targetCenterY, 2));

    // Nếu khoảng cách nhỏ hơn bán kính của Đích (tâm bi lọt vào Đích)
    if (distance < targetSize / 2) {
      _gameWon = true; // Dừng chuyển động của bi
      _showWinDialog();
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Người dùng phải bấm nút
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('CHIẾN THẮNG! 🏆'),
          content: const Text('Bạn đã đưa quả bi về đích thành công.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Chơi tiếp'),
              onPressed: () {
                Navigator.of(context).pop();
                _respawnTarget(); // Di chuyển đích
                _gameWon = false; // Cho phép bi di chuyển trở lại
              },
            ),
          ],
        );
      },
    );
  }

  // Hàm nâng cao: Di chuyển Đích đến vị trí ngẫu nhiên mới
  void _respawnTarget() {
    setState(() {
      targetX = _random.nextDouble() * (screenWidth - targetSize);
      targetY = _random.nextDouble() * (screenHeight - targetSize);
    });
  }

  @override
  void dispose() {
    // Hủy lắng nghe cảm biến khi không dùng nữa
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Lăn Bi Thăng Bằng'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Lấy kích thước màn hình thực tế (sau khi trừ đi AppBar)
          screenWidth = constraints.maxWidth;
          screenHeight = constraints.maxHeight;

          // Khởi tạo vị trí ban đầu (chỉ chạy 1 lần)
          if (!_isInitialized) {
            // Đặt quả bi ở giữa màn hình
            ballX = (screenWidth - ballSize) / 2;
            ballY = (screenHeight - ballSize) / 2;
            // Đặt đích ở vị trí cố định ban đầu
            targetX = screenWidth * 0.2;
            targetY = screenHeight * 0.2;
            _isInitialized = true;
          }

          return Stack(
            children: [
              // Đích (cố định)
              Positioned(
                left: targetX,
                top: targetY,
                child: Container(
                  width: targetSize,
                  height: targetSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey[700]!, width: 4),
                    color: Colors.grey[300],
                  ),
                  // Thêm vòng tròn ở giữa cho đẹp
                  child: Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[700]
                      ),
                    ),
                  ),
                ),
              ),

              // Quả bi (di chuyển)
              Positioned(
                left: ballX,
                top: ballY,
                child: Container(
                  width: ballSize,
                  height: ballSize,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blueAccent,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(2, 2),
                        )
                      ]
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}