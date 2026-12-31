import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/core/rainwater_constants.dart';
import 'package:rainwater_calculator/models/rainwater_calculation.dart';
import 'package:rainwater_calculator/services/rainwater_calculator_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('RainwaterCalculatorService computes metric harvest and tank size', () {
    final result = RainwaterCalculatorService.calculate(
      id: '1',
      label: 'Test Roof',
      roofAreaInput: 100,
      rainfallInput: 800,
      roofMaterial: RoofMaterial.metalSheet,
      dailyDemandLiters: 200,
      unit: MeasurementUnit.metric,
    );

    // 100 * 800 * 0.90 = 72000; firstFlush = 50; net = 71950
    expect(result.harvestableLiters, closeTo(71950, 0.01));
    expect(result.firstFlushLiters, closeTo(50, 0.01));
    expect(result.recommendedTankLiters, 10000);
    expect(result.supplyDays, closeTo(71950 / 200, 0.01));
  });

  test('RainwaterCalculatorService handles small harvest (< 1000 L) safely', () {
    final result = RainwaterCalculatorService.calculate(
      id: '2',
      label: 'Small Shed',
      roofAreaInput: 10,
      rainfallInput: 50,
      roofMaterial: RoofMaterial.greenRoof,
      dailyDemandLiters: 50,
      unit: MeasurementUnit.metric,
    );

    expect(result.harvestableLiters, closeTo(170, 0.01));
    expect(result.recommendedTankLiters, 1000);
  });

  test('RainwaterCalculation JSON roundtrip preserves fields', () {
    final original = RainwaterCalculatorService.calculate(
      id: '42',
      label: 'Garage',
      roofAreaInput: 500,
      rainfallInput: 30,
      roofMaterial: RoofMaterial.concreteTile,
      dailyDemandLiters: 150,
      unit: MeasurementUnit.imperial,
      timestamp: DateTime.utc(2026, 12, 31, 10, 0),
    );

    final decoded = RainwaterCalculation.tryFromJson(original.toJson());
    expect(decoded, isNotNull);
    expect(decoded!.id, '42');
    expect(decoded.label, 'Garage');
    expect(decoded.roofMaterial, RoofMaterial.concreteTile);
    expect(decoded.harvestableLiters, closeTo(original.harvestableLiters, 0.001));
  });

  testWidgets('App shell calculates and saves plan to history', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pumpAndSettle();

    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);

    // Navigate to Calculate tab
    await tester.tap(find.text('Start calculation'));
    await tester.pumpAndSettle();

    // Save default plan
    await tester.ensureVisible(find.text('Save Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Plan'));
    await tester.pumpAndSettle();

    // Navigate to History tab and verify saved item
    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Home Roof'), findsOneWidget);
  });
}
