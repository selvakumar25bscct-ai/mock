/// Domain constants and roof surface runoff coefficients for rainwater harvesting.
library;

enum RoofMaterial {
  metalSheet(
    label: 'Metal / Tin Roof',
    runoffCoefficient: 0.90,
    description: 'Smooth corrugated or standing-seam metal; highest yield.',
  ),
  concreteTile(
    label: 'Concrete / Clay Tile',
    runoffCoefficient: 0.80,
    description: 'Standard pitched tile roof; slight absorption loss.',
  ),
  flatConcrete(
    label: 'Flat Concrete Slab',
    runoffCoefficient: 0.75,
    description: 'RCC terrace; minor evaporation and ponding losses.',
  ),
  asphaltShingle(
    label: 'Asphalt Shingle',
    runoffCoefficient: 0.82,
    description: 'Textured shingle surface; good collection efficiency.',
  ),
  greenRoof(
    label: 'Vegetated / Green Roof',
    runoffCoefficient: 0.35,
    description: 'Soil and plants retain most rainfall; low runoff.',
  );

  const RoofMaterial({
    required this.label,
    required this.runoffCoefficient,
    required this.description,
  });

  final String label;
  final double runoffCoefficient;
  final String description;
}

enum MeasurementUnit {
  metric(areaLabel: 'm²', rainLabel: 'mm', volumeLabel: 'L'),
  imperial(areaLabel: 'sq ft', rainLabel: 'in', volumeLabel: 'gal');

  const MeasurementUnit({
    required this.areaLabel,
    required this.rainLabel,
    required this.volumeLabel,
  });

  final String areaLabel;
  final String rainLabel;
  final String volumeLabel;
}

abstract final class RainwaterConstants {
  /// Standard first-flush diversion recommendation: 0.5 L per m² of roof area.
  static const double firstFlushLitersPerSqMeter = 0.5;

  /// Conversion constants.
  static const double sqFeetToSqMeters = 0.092903;
  static const double inchesToMillimeters = 25.4;
  static const double litersPerGallon = 3.78541;

  /// Common tank sizes in liters for recommendation matching.
  static const List<int> standardTankSizesLiters = [
    1000,
    2000,
    5000,
    10000,
    15000,
    25000,
    50000,
  ];
}
