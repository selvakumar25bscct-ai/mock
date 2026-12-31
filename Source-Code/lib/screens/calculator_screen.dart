import 'package:material_ui/material_ui.dart';

import '../core/rainwater_constants.dart';
import '../models/rainwater_calculation.dart';
import '../providers/rainwater_state.dart';
import '../services/rainwater_calculator_service.dart';
import '../widgets/reusable_cards.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.state});

  final RainwaterState state;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController(text: 'Home Roof');
  final _areaController = TextEditingController(text: '120');
  final _rainfallController = TextEditingController(text: '850');
  final _demandController = TextEditingController(text: '250');

  RoofMaterial _selectedMaterial = RoofMaterial.metalSheet;
  RainwaterCalculation? _preview;

  @override
  void dispose() {
    _labelController.dispose();
    _areaController.dispose();
    _rainfallController.dispose();
    _demandController.dispose();
    super.dispose();
  }

  String? _validatePositiveNumber(String? value, String fieldName) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid $fieldName > 0';
    }
    return null;
  }

  RainwaterCalculation? _computeFromForm() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return null;
    }
    final area = double.parse(_areaController.text.trim());
    final rainfall = double.parse(_rainfallController.text.trim());
    final demand = double.tryParse(_demandController.text.trim()) ?? 0;

    return RainwaterCalculatorService.calculate(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      label: _labelController.text,
      roofAreaInput: area,
      rainfallInput: rainfall,
      roofMaterial: _selectedMaterial,
      dailyDemandLiters: demand < 0 ? 0 : demand,
      unit: widget.state.unit,
    );
  }

  void _calculatePreview() {
    final result = _computeFromForm();
    if (result == null) return;
    setState(() => _preview = result);
  }

  Future<void> _saveCalculation() async {
    final result = _computeFromForm();
    if (result == null) return;
    setState(() => _preview = result);
    await widget.state.addCalculation(result);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${result.label}" to history')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.state.unit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rainwater calculator'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<MeasurementUnit>(
              segments: const [
                ButtonSegment(value: MeasurementUnit.metric, label: Text('Metric')),
                ButtonSegment(value: MeasurementUnit.imperial, label: Text('Imperial')),
              ],
              selected: {unit},
              onSelectionChanged: (selection) {
                widget.state.setUnit(selection.first);
                setState(() => _preview = null);
              },
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Plan name',
                prefixIcon: Icon(Icons.label_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _areaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Roof area (${unit.areaLabel})',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) => _validatePositiveNumber(v, 'roof area'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _rainfallController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Rainfall (${unit.rainLabel})',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) => _validatePositiveNumber(v, 'rainfall'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _demandController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Daily demand (L/day, optional)',
                prefixIcon: Icon(Icons.water_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Roof surface (${(_selectedMaterial.runoffCoefficient * 100).round()}% runoff)',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RoofMaterial.values.map((material) {
                return ChoiceChip(
                  label: Text(material.label),
                  selected: _selectedMaterial == material,
                  onSelected: (_) => setState(() => _selectedMaterial = material),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _calculatePreview,
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Calculate'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _saveCalculation,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Save Plan'),
                  ),
                ),
              ],
            ),
            if (_preview != null) ...[
              const SizedBox(height: 22),
              Text(
                'Estimated Result',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              CalculationResultCard(calculation: _preview!, unit: unit),
            ],
          ],
        ),
      ),
    );
  }
}
