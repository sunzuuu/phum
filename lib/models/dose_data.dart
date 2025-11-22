// lib/models/dose_data.dart
class DoseData {
  final double mlA;
  final double mlB;
  final double totalMl;
  final double predictedEC;
  final bool withinTarget;
  final String status;

  // meta (optional)
  final double? ecNow;     // ec_now_uS จาก payload
  final double? volumeMl;  // volume_ml จาก payload
  final bool? pump;        // pump state จาก payload

  DoseData({
    required this.mlA,
    required this.mlB,
    required this.totalMl,
    required this.predictedEC,
    required this.withinTarget,
    required this.status,
    this.ecNow,
    this.volumeMl,
    this.pump,
  });

  factory DoseData.fromJson(Map<String, dynamic> json) {
    // ESP32 ส่งแบบนี้:
    // { "type":"dose_update", "ec_now_uS":71, "dose": { "total_ml":2.4, "mlA":1.2, "mlB":1.2, ... } }
    // รองรับทั้งแบบใหม่ (มี "dose": {...}) และแบบเก่า (ไม่มี "dose")
    final Map<String, dynamic> dose =
    (json['dose'] is Map<String, dynamic>) ? (json['dose'] as Map<String, dynamic>) : json;

    double _toD(v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    bool _toB(v) => v == true || v == 'true';

    return DoseData(
      mlA:         _toD(dose['mlA'] ?? dose['a_ml'] ?? 0),
      mlB:         _toD(dose['mlB'] ?? dose['b_ml'] ?? 0),
      totalMl:     _toD(dose['total_ml'] ?? dose['totalMl'] ?? 0),
      predictedEC: _toD(dose['predictedEC'] ?? 0),
      withinTarget: _toB(dose['withinTarget']),
      status:      (dose['status'] ?? (_toB(dose['withinTarget']) ? 'in_range' : 'low')).toString(),

      // meta (optional)
      ecNow:    _toD(json['ec_now_uS']),
      volumeMl: _toD(json['volume_ml']),
      pump:     _toB(json['pump']),
    );
  }
}
