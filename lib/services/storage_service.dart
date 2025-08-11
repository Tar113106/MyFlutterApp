import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _scheduleKey = 'selected_schedule';

  // บันทึกข้อมูลตารางเรียนลงใน SharedPreferences
  static Future<void> saveSchedule(List<Map<String, dynamic>> schedule) async {
    final prefs = await SharedPreferences.getInstance();
    // แปลง List<Map> เป็น String เพื่อบันทึก
    String scheduleJson = jsonEncode(schedule);
    await prefs.setString(_scheduleKey, scheduleJson);
  }

  // โหลดข้อมูลตารางเรียนจาก SharedPreferences
  static Future<List<Map<String, dynamic>>> loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    // ดึง String ที่บันทึกไว้
    String? scheduleJson = prefs.getString(_scheduleKey);
    if (scheduleJson != null) {
      // แปลง String กลับเป็น List<Map>
      List<dynamic> decoded = jsonDecode(scheduleJson);
      return decoded.map((item) => item as Map<String, dynamic>).toList();
    }
    return [];
  }
}