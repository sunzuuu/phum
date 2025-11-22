// lib/services/storage.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../models/farm_config.dart';

class Storage {
  static const _kCfg = 'farm_config_v1';
  static const _kHistoryPrefix = 'history_'; // ต่อท้ายด้วยชื่อฟาร์ม

  /// โหลดค่าคอนฟิกของฟาร์ม (ครั้งแรกจะเป็น null)
  static Future<FarmConfig?> loadConfig() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_kCfg);
    if (s == null) return null;
    try {
      return FarmConfig.decode(s);
    } catch (_) {
      // ถ้า decode ไม่ได้ (เวอร์ชันเก่า/ข้อมูลเสีย) ให้ถือว่า first-run
      return null;
    }
  }

  /// บันทึกค่าคอนฟิกของฟาร์ม
  static Future<void> saveConfig(FarmConfig cfg) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kCfg, FarmConfig.encode(cfg));
  }

  /// เก็บประวัติ EC แบบง่าย ๆ เป็น list<double> (จำกัดล่าสุด 500 รายการ)
  static Future<void> addHistory(double ec, String farmName) async {
    final p = await SharedPreferences.getInstance();
    final key = '$_kHistoryPrefix$farmName';
    final list = p.getStringList(key) ?? <String>[];
    list.add(ec.toStringAsFixed(2));
    final trimmed = list.length > 500 ? list.sublist(list.length - 500) : list;
    await p.setStringList(key, trimmed);
  }

  /// โหลดประวัติ EC
  static Future<List<double>> loadHistory(String farmName) async {
    final p = await SharedPreferences.getInstance();
    final key = '$_kHistoryPrefix$farmName';
    final raw = p.getStringList(key) ?? <String>[];
    return raw.map((e) => double.tryParse(e) ?? 0).toList();
  }

  /// (ตัวเลือก) ล้างคอนฟิก/ประวัติ – ใช้ทดสอบ flow first-run
  static Future<void> clearAll({String? farmName}) async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kCfg);
    if (farmName != null) {
      await p.remove('$_kHistoryPrefix$farmName');
    }
  }
}
