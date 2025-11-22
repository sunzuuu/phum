import 'dart:convert';

class FarmConfig {
  final String farmName;
  final double targetECMin;
  final double targetECMax;
  final double waterLiters;
  final double? defaultFertCc; // หรือ fertilizerPotency ถ้ามี

  const FarmConfig({
    required this.farmName,
    required this.targetECMin,
    required this.targetECMax,
    required this.waterLiters,
    this.defaultFertCc,
  });

  FarmConfig copyWith({
    String? farmName,
    double? targetECMin,
    double? targetECMax,
    double? waterLiters,
    double? defaultFertCc,
  }) {
    return FarmConfig(
      farmName: farmName ?? this.farmName,
      targetECMin: targetECMin ?? this.targetECMin,
      targetECMax: targetECMax ?? this.targetECMax,
      waterLiters: waterLiters ?? this.waterLiters,
      defaultFertCc: defaultFertCc ?? this.defaultFertCc,
    );
  }

  Map<String, dynamic> toJson() => {
    'farmName': farmName,
    'targetECMin': targetECMin,
    'targetECMax': targetECMax,
    'waterLiters': waterLiters,
    'defaultFertCc': defaultFertCc,
  };

  factory FarmConfig.fromJson(Map<String, dynamic> json) => FarmConfig(
    farmName: json['farmName'] as String? ?? 'ฟาร์มของฉัน',
    targetECMin: (json['targetECMin'] as num).toDouble(),
    targetECMax: (json['targetECMax'] as num).toDouble(),
    waterLiters: (json['waterLiters'] as num).toDouble(),
    defaultFertCc: (json['defaultFertCc'] as num?)?.toDouble(),
  );

  /// เพิ่มสองเมธอดนี้ 👇 เพื่อให้ storage.dart ใช้งานได้
  static String encode(FarmConfig c) => jsonEncode(c.toJson());
  static FarmConfig decode(String s) => FarmConfig.fromJson(jsonDecode(s));
}
