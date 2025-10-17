import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/survey_point.dart';

class DataService {
  static const _fileName = 'schoolyard_map_data.json';

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/$_fileName');
  }

  Future<List<SurveyPoint>> readSurveyPoints() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) {
        return [];
      }
      final contents = await file.readAsString();
      final List<dynamic> jsonList = json.decode(contents);
      return jsonList.map((json) => SurveyPoint.fromJson(json)).toList();
    } catch (e) {
      print("Error reading file: $e");
      return [];
    }
  }

  Future<void> writeSurveyPoint(SurveyPoint point) async {
    try {
      final file = await _localFile;
      List<SurveyPoint> points = await readSurveyPoints();
      points.add(point);
      final jsonList = points.map((p) => p.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      print("Error writing file: $e");
    }
  }
}