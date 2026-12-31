import '../core/rainwater_constants.dart';
import '../models/rainwater_calculation.dart';

/// Pure, stateless calculation engine for rainwater harvesting estimates.
abstract final class RainwaterCalculatorService {
  /// Computes harvestable rainwater, first-flush volume, and recommended tank size.
  ///
  /// Formula: `V (liters) = Area (m²) * Rainfall (mm) * Runoff Coefficient`.
  static RainwaterCalculation calculate({
    required String id,
    required String label,
    required double roofAreaInput,
    required double rainfallInput,
    required RoofMaterial roofMaterial,
    required double dailyDemandLiters,
    required MeasurementUnit unit,
    DateTime? timestamp,
  }) {
    final areaSqM = unit == MeasurementUnit.metric
        ? roofAreaInput
        : roofAreaInput * RainwaterConstants.sqFeetToSqMeters;
    final rainMm = unit == MeasurementUnit.metric
        ? rainfallInput
        : rainfallInput * RainwaterConstants.inchesToMillimeters;

    final grossLiters = areaSqM * rainMm * roofMaterial.runoffCoefficient;
    final firstFlush = areaSqM * RainwaterConstants.firstFlushLitersPerSqMeter;
    final netHarvestable = (grossLiters - firstFlush).clamp(0.0, double.infinity);

    final supplyDays =
        dailyDemandLiters > 0 ? netHarvestable / dailyDemandLiters : 0.0;

    final recommendedTank = _recommendTankSize(
      netHarvestable: netHarvestable,
      dailyDemandLiters: dailyDemandLiters,
    );

    return RainwaterCalculation(
      id: id,
      label: label.trim().isEmpty ? 'Roof Plan' : label.trim(),
      roofAreaSqMeters: areaSqM,
      rainfallMm: rainMm,
      roofMaterial: roofMaterial,
      dailyDemandLiters: dailyDemandLiters,
      harvestableLiters: netHarvestable,
      firstFlushLiters: firstFlush,
      recommendedTankLiters: recommendedTank,
      supplyDays: supplyDays,
      createdAt: timestamp ?? DateTime.now(),
    );
  }

  static int _recommendTankSize({
    required double netHarvestable,
    required double dailyDemandLiters,
  }) {
    if (netHarvestable <= 1000.0) {
      return RainwaterConstants.standardTankSizesLiters.first;
    }
    // Target ~30 days of reserve or 20% of total harvestable volume, whichever is practical.
    final targetBuffer = dailyDemandLiters > 0
        ? (dailyDemandLiters * 30).clamp(1000.0, netHarvestable)
        : netHarvestable * 0.20;

    for (final size in RainwaterConstants.standardTankSizesLiters) {
      if (size >= targetBuffer) {
        return size;
      }
    }
    return RainwaterConstants.standardTankSizesLiters.last;
  }

  static String formatVolume(double liters, MeasurementUnit unit) {
    if (unit == MeasurementUnit.metric) {
      if (liters >= 1000) {
        return '${(liters / 1000).toStringAsFixed(2)} kL (${liters.round()} L)';
      }
      return '${liters.toStringAsFixed(0)} L';
    }
    final gallons = liters / RainwaterConstants.litersPerGallon;
    return '${gallons.toStringAsFixed(0)} gal';
  }
}
