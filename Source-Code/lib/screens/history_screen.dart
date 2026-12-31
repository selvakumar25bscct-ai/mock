import 'package:material_ui/material_ui.dart';

import '../providers/rainwater_state.dart';
import '../widgets/reusable_cards.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.state,
    required this.onStartCalculation,
  });

  final RainwaterState state;
  final VoidCallback onStartCalculation;

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all saved plans?'),
        content: const Text('This removes all saved rainwater calculations from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (state.history.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              onPressed: () => _confirmClearAll(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: state.history.isEmpty
          ? EmptyStateView(
              icon: Icons.history_outlined,
              title: 'No saved calculations',
              message: 'Run a rainwater calculation and save it to compare roof plans.',
              actionLabel: 'Calculate now',
              onAction: onStartCalculation,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = state.history[index];
                return CalculationResultCard(
                  calculation: item,
                  unit: state.unit,
                  onDelete: () => state.removeCalculation(item.id),
                );
              },
            ),
    );
  }
}
