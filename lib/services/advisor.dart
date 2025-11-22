// lib/services/advisor.dart
import '../models/farm_config.dart';

class EcAdvice {
  final double fertMl;   // ปริมาณปุ๋ยที่แนะนำ (mL ของสารละลาย)
  final String message;  // ข้อความสั้นๆ สำหรับโชว์ UI
  const EcAdvice({required this.fertMl, required this.message});
}

/// แนะนำการปรับ EC จากค่า ณ ปัจจุบัน (ecNow) ให้เข้า "ช่วงล่าง" (targetECMin)
/// สูตรโดยย่อ:
///   ปริมาณ (mL) = (ส่วนต่าง EC * ปริมาตรน้ำ L) / (ความแรงปุ๋ย * 100)
///
/// NOTE: ใช้ค่า "ความแรงปุ๋ย" คงที่ชั่วคราว = 1.0 µS/mL/100L
/// หากคุณเพิ่มฟิลด์ fertilizerPotency ใน FarmConfig แล้ว ให้แทนที่ `potencyPer100L` ด้วยค่าจริง
EcAdvice assessEC({
  required double ecNow,
  required FarmConfig cfg,
}) {
  // ส่วนต่างที่ต้องเพิ่มเพื่อให้ถึงขั้นต่ำของช่วงเป้าหมาย
  final delta = (cfg.targetECMin - ecNow);
  final needed = delta.clamp(0, 10000); // ไม่ให้ติดลบ

  // ความแรงปุ๋ยชั่วคราว (µS ต่อ mL ต่อ 100L)
  const double potencyPer100L = 1.0;

  // ปริมาณปุ๋ย (mL)
  final ml = (needed * cfg.waterLiters) / (potencyPer100L * 100.0);

  return EcAdvice(
    fertMl: ml,
    message: 'เติมปุ๋ย ~${ml.toStringAsFixed(0)} mL',
  );
}
