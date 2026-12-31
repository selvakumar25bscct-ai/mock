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

/// Dedicated profile screen for viewing, editing, and deactivating a feeding point.
class FeedingPointProfileScreen extends StatelessWidget {
  const FeedingPointProfileScreen({
    super.key,
    required this.state,
    required this.feedingPointId,
  });

  final StraySparkState state;
  final int feedingPointId;

  FeedingPoint? _findFeedingPoint() {
    for (final p in state.feedingPoints) {
      if (p.id == feedingPointId) return p;
    }
    return null;
  }

  Future<void> _editFeedingPoint(BuildContext context, FeedingPoint point) async {
    final name = TextEditingController(text: point.name);
    final address = TextEditingController(text: point.address);
    final description = TextEditingController(text: point.accessNotes ?? '');
    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<FeedingPoint?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit feeding point'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: name,
                  label: 'Point name',
                  prefixIcon: Icons.place_outlined,
                  maxLength: 100,
                  validator: (v) =>
                      AppValidators.safeText(v, maxLength: 100, fieldName: 'Name'),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                AppTextField(
                  controller: address,
                  label: 'Address',
                  prefixIcon: Icons.location_on_outlined,
                  maxLength: 200,
                  validator: (v) =>
                      AppValidators.safeText(v, maxLength: 200, fieldName: 'Address'),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                AppTextField(
                  controller: description,
                  label: 'Description',
                  prefixIcon: Icons.description_outlined,
                  maxLength: 500,
                  validator: (v) =>
                      AppValidators.safeText(
                        v,
                        required: false,
                        maxLength: 500,
                        fieldName: 'Description',
                      ),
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
              Navigator.pop(dialogContext, FeedingPoint(
                id: point.id,
                name: name.text.trim(),
                address: address.text.trim(),
                accessNotes: description.text.trim().isEmpty
                    ? null
                    : description.text.trim(),
                isActive: point.isActive,
              ));
            },
          ),
        ],
      ),
    );

    name.dispose();
    address.dispose();
    description.dispose();

    if (updated == null || !context.mounted) return;

    final result = await AppErrorHelpers.runSafely(
      () => state.updateFeedingPoint(point.id!, updated),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(context, 'Updated ${updated.name}');
    } else {
      AppSnackbars.showError(context, result.errorMessage!);
    }
  }

  Future<void> _toggleActive(BuildContext context, FeedingPoint point) async {
    final nextActive = !point.isActive;
    if (!nextActive) {
      final confirmed = await AppConfirmDialog.show(
        context,
        title: 'Deactivate ${point.name}?',
        message:
            'Inactive feeding points stay in visit history but are hidden from new schedules.',
        confirmLabel: 'Deactivate',
        isDestructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }

    final result = await AppErrorHelpers.runSafely(
      () => state.setFeedingPointActive(point.id!, nextActive),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(
        context,
        nextActive
            ? '${point.name} reactivated'
            : '${point.name} deactivated',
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
        final point = _findFeedingPoint();
        if (point == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Feeding point')),
            body: EmptyStateView(
              icon: Icons.location_off_outlined,
              title: 'Feeding point not found',
              message: 'This feeding point record may have been removed.',
              actionLabel: 'Go back',
              onAction: () => Navigator.of(context).maybePop(),
            ),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Feeding point'),
            actions: [
              if (state.canWrite)
                IconButton(
                  tooltip: 'Edit feeding point',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editFeedingPoint(context, point),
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
                              Icons.place,
                              size: 28,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: AppTokens.spaceLg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(point.name, style: textTheme.titleLarge),
                                const SizedBox(height: AppTokens.spaceXs),
                                Chip(
                                  label: Text(
                                    point.isActive ? 'Active' : 'Inactive',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      AppListItem(
                        leadingIcon: Icons.location_on_outlined,
                        title: 'Address',
                        subtitle: point.address,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      AppListItem(
                        leadingIcon: Icons.description_outlined,
                        title: 'Description',
                        subtitle: point.accessNotes ?? 'Not provided',
                      ),
                      const SizedBox(height: AppTokens.spaceLg),
                      Row(
                        children: [
                          if (state.canWrite) ...[
                            Expanded(
                              child: AppPrimaryButton(
                                label: 'Edit feeding point',
                                icon: Icons.edit_outlined,
                                onPressed: () => _editFeedingPoint(context, point),
                              ),
                            ),
                            const SizedBox(width: AppTokens.spaceMd),
                          ],
                          Expanded(
                            child: AppSecondaryButton(
                              label: point.isActive ? 'Deactivate' : 'Reactivate',
                              icon: point.isActive
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              onPressed: state.canWrite
                                  ? () => _toggleActive(context, point)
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
