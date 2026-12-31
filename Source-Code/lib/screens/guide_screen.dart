import 'package:material_ui/material_ui.dart';

import '../core/rainwater_constants.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Water guide')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Core Formula',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Net Harvest (L) = (Roof Area m² × Rainfall mm × Runoff Coefficient) − First Flush (0.5 L/m²)',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Roof Runoff Coefficients',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...RoofMaterial.values.map(
            (material) => Card(
              color: colors.surfaceContainerLow,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(material.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(material.description),
                trailing: Chip(
                  label: Text('${(material.runoffCoefficient * 100).round()}%'),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Maintenance Checklist',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Clean gutters and leaf screens before monsoon/rainy seasons.'),
                  SizedBox(height: 6),
                  Text('• Drain and inspect the first-flush diverter after heavy storms.'),
                  SizedBox(height: 6),
                  Text('• Keep storage tanks opaque and sealed to prevent algae and mosquitoes.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
