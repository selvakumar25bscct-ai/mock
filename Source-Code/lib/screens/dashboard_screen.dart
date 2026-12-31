import 'package:material_ui/material_ui.dart';

import '../providers/rainwater_state.dart';
import '../services/rainwater_calculator_service.dart';
import '../widgets/reusable_cards.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.state,
    required this.onCalculate,
    required this.onViewHistory,
  });

  final RainwaterState state;
  final VoidCallback onCalculate;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final latest = state.latestCalculation;
    final totalFormatted = RainwaterCalculatorService.formatVolume(
      state.totalHarvestableLiters,
      state.unit,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RainWater',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Collection planner',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Switch theme mode',
                onPressed: state.cycleThemeMode,
                icon: Icon(switch (state.themeMode) {
                  ThemeMode.system => Icons.brightness_auto_outlined,
                  ThemeMode.light => Icons.light_mode_outlined,
                  ThemeMode.dark => Icons.dark_mode_outlined,
                }),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'READY TO PLAN?',
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Estimate your rainwater potential',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onCalculate,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.primary,
                  ),
                  icon: const Icon(Icons.calculate),
                  label: const Text('Start calculation'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: MetricStatCard(
                  icon: Icons.water_drop_outlined,
                  label: 'Saved Yield',
                  value: totalFormatted,
                  subtitle: 'Across ${state.history.length} plan(s)',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.storage_outlined,
                  label: 'Latest Tank',
                  value: latest != null ? '${latest.recommendedTankLiters} L' : '—',
                  subtitle: latest != null ? latest.roofMaterial.label : 'No plan yet',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (latest != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Latest Calculation',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                TextButton(
                  onPressed: onViewHistory,
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CalculationResultCard(calculation: latest, unit: state.unit),
          ],
        ],
      ),
    );
  }
}
