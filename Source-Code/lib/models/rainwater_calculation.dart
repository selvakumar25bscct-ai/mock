import '../core/rainwater_constants.dart';

/// Immutable record of a single rainwater harvesting calculation.
class RainwaterCalculation {
  const RainwaterCalculation({
    required this.id,
    required this.label,
    required this.roofAreaSqMeters,
    required this.rainfallMm,
    required this.roofMaterial,
    required this.dailyDemandLiters,
    required this.harvestableLiters,
    required this.firstFlushLiters,
    required this.recommendedTankLiters,
    required this.supplyDays,
    required this.createdAt,
  });

  final String id;
  final String label;
  final double roofAreaSqMeters;
  final double rainfallMm;
  final RoofMaterial roofMaterial;
  final double dailyDemandLiters;
  final double harvestableLiters;
  final double firstFlushLiters;
  final int recommendedTankLiters;
  final double supplyDays;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'roofAreaSqMeters': roofAreaSqMeters,
        'rainfallMm': rainfallMm,
        'roofMaterial': roofMaterial.name,
        'dailyDemandLiters': dailyDemandLiters,
        'harvestableLiters': harvestableLiters,
        'firstFlushLiters': firstFlushLiters,
        'recommendedTankLiters': recommendedTankLiters,
        'supplyDays': supplyDays,
        'createdAt': createdAt.toIso8601String(),
      };

  static RainwaterCalculation? tryFromJson(Map<String, dynamic> json) {
    try {
      final materialName = json['roofMaterial'] as String?;
      final material = RoofMaterial.values.firstWhere(
        (m) => m.name == materialName,
        orElse: () => RoofMaterial.metalSheet,
      );
      return RainwaterCalculation(
        id: json['id'] as String,
        label: (json['label'] as String?)?.trim().isNotEmpty == true
            ? (json['label'] as String).trim()
            : 'Roof Plan',
        roofAreaSqMeters: (json['roofAreaSqMeters'] as num).toDouble(),
        rainfallMm: (json['rainfallMm'] as num).toDouble(),
        roofMaterial: material,
        dailyDemandLiters: (json['dailyDemandLiters'] as num).toDouble(),
        harvestableLiters: (json['harvestableLiters'] as num).toDouble(),
        firstFlushLiters: (json['firstFlushLiters'] as num).toDouble(),
        recommendedTankLiters: (json['recommendedTankLiters'] as num).toInt(),
        supplyDays: (json['supplyDays'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
    } catch (_) {
      return null;
    }
  }
}
