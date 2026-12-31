import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../providers/strayspark_state.dart';
import '../theme/app_tokens.dart';
import '../utils/app_error_helpers.dart';
import '../utils/app_validators.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_form_fields.dart';
import '../widgets/app_list_items.dart';
import '../widgets/reusable_cards.dart';

/// Dedicated profile screen for viewing, editing, and deactivating a supply.
class SupplyProfileScreen extends StatelessWidget {
  const SupplyProfileScreen({
    super.key,
    required this.state,
    required this.supplyId,
  });

  final StraySparkState state;
  final int supplyId;

  Supply? _findSupply() {
    for (final s in state.supplies) {
      if (s.id == supplyId) return s;
    }
    return null;
  }

  Future<void> _editSupply(BuildContext context, Supply supply) async {
    final name = TextEditingController(text: supply.name);
    final unit = TextEditingController(text: supply.unit);
    var category = supply.category;
    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<Supply?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Edit supply'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: name,
                    label: 'Supply name',
                    prefixIcon: Icons.inventory_2_outlined,
                    maxLength: 100,
                    validator: (v) =>
                        AppValidators.safeText(v, maxLength: 100, fieldName: 'Name'),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  AppTextField(
                    controller: unit,
                    label: 'Unit (kg, bags, litres...)',
                    prefixIcon: Icons.scale_outlined,
                    maxLength: 20,
                    validator: (v) =>
                        AppValidators.safeText(v, maxLength: 20, fieldName: 'Unit'),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'food', child: Text('Food')),
                      DropdownMenuItem(value: 'water', child: Text('Water')),
                      DropdownMenuItem(
                          value: 'containers', child: Text('Containers')),
                      DropdownMenuItem(value: 'other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => category = value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            AppPrimaryButton(
              label: 'Save changes',
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext, Supply(
                  id: supply.id,
                  name: name.text.trim(),
                  unit: unit.text.trim(),
                  category: category,
                  isActive: supply.isActive,
                ));
              },
            ),
          ],
        ),
      ),
    );

    name.dispose();
    unit.dispose();

    if (updated == null || !context.mounted) return;

    final result = await AppErrorHelpers.runSafely(
      () => state.updateSupply(supply.id!, updated),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(context, 'Updated ${updated.name}');
    } else {
      AppSnackbars.showError(context, result.errorMessage!);
    }
  }

  Future<void> _toggleActive(BuildContext context, Supply supply) async {
    final nextActive = !supply.isActive;
    if (!nextActive) {
      final confirmed = await AppConfirmDialog.show(
        context,
        title: 'Deactivate ${supply.name}?',
        message:
            'Inactive supplies stay in stock records but are hidden from new entries.',
        confirmLabel: 'Deactivate',
        isDestructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }

    final result = await AppErrorHelpers.runSafely(
      () => state.setSupplyActive(supply.id!, nextActive),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(
        context,
        nextActive
            ? '${supply.name} reactivated'
            : '${supply.name} deactivated',
      );
    } else {
      AppSnackbars.showError(context, result.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final supply = _findSupply();
        if (supply == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Supply')),
            body: EmptyStateView(
              icon: Icons.inventory_outlined,
              title: 'Supply not found',
              message: 'This supply record may have been removed.',
              actionLabel: 'Go back',
              onAction: () => Navigator.of(context).maybePop(),
            ),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final stock = state.stock
            .where((item) => item.supplyId == supply.id)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Supply'),
            actions: [
              if (state.canWrite)
                IconButton(
                  tooltip: 'Edit supply',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editSupply(context, supply),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colors.primaryContainer,
                            child: Icon(
                              Icons.inventory_2,
                              size: 28,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: AppTokens.spaceLg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(supply.name, style: textTheme.titleLarge),
                                const SizedBox(height: AppTokens.spaceXs),
                                Chip(
                                  label: Text(
                                    supply.isActive ? 'Active' : 'Inactive',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      AppListItem(
                        leadingIcon: Icons.category_outlined,
                        title: 'Category',
                        subtitle: supply.category,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      AppListItem(
                        leadingIcon: Icons.scale_outlined,
                        title: 'Unit',
                        subtitle: supply.unit,
                      ),
                      const SizedBox(height: AppTokens.spaceLg),
                      Text(
                        'Stock by feeding point',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      if (stock.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(AppTokens.spaceMd),
                          child: Text('No stock recorded at any feeding point.'),
                        )
                      else
                        ...stock.map(
                          (item) => Card(
                            margin: const EdgeInsets.only(bottom: AppTokens.spaceSm),
                            child: ListTile(
                              leading: Icon(
                                item.quantityOnHand <= item.lowStockAt
                                    ? Icons.warning_amber_outlined
                                    : Icons.inventory_outlined,
                                color: item.quantityOnHand <= item.lowStockAt
                                    ? colors.error
                                    : null,
                              ),
                              title: Text(item.feedingPointName),
                              subtitle: Text(
                                '${item.quantityOnHand} ${item.unit} on hand'
                                '${item.quantityOnHand <= item.lowStockAt ? ' • Low stock' : ''}',
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: AppTokens.spaceLg),
                      Row(
                        children: [
                          if (state.canWrite) ...[
                            Expanded(
                              child: AppPrimaryButton(
                                label: 'Edit supply',
                                icon: Icons.edit_outlined,
                                onPressed: () => _editSupply(context, supply),
                              ),
                            ),
                            const SizedBox(width: AppTokens.spaceMd),
                          ],
                          Expanded(
                            child: AppSecondaryButton(
                              label: supply.isActive ? 'Deactivate' : 'Reactivate',
                              icon: supply.isActive
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              onPressed: state.canWrite
                                  ? () => _toggleActive(context, supply)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
