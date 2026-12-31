import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../providers/strayspark_state.dart';
import '../theme/app_tokens.dart';
import '../utils/app_error_helpers.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_list_items.dart';
import '../widgets/reusable_cards.dart';
import '../widgets/volunteer_form_dialog.dart';

/// Dedicated profile screen for viewing, editing, and deactivating a volunteer.
class VolunteerProfileScreen extends StatelessWidget {
  const VolunteerProfileScreen({
    super.key,
    required this.state,
    required this.volunteerId,
  });

  final StraySparkState state;
  final int volunteerId;

  Volunteer? _findVolunteer() {
    for (final v in state.volunteers) {
      if (v.id == volunteerId) return v;
    }
    return null;
  }

  Future<void> _editVolunteer(BuildContext context, Volunteer volunteer) async {
    final updated = await VolunteerFormDialog.show(context, initial: volunteer);
    if (updated == null || !context.mounted) return;

    final result = await AppErrorHelpers.runSafely(
      () => state.updateVolunteer(volunteer.id!, updated),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(context, 'Updated ${updated.name}');
    } else {
      AppSnackbars.showError(context, result.errorMessage!);
    }
  }

  Future<void> _toggleActive(BuildContext context, Volunteer volunteer) async {
    final nextActive = !volunteer.isActive;
    if (!nextActive) {
      final confirmed = await AppConfirmDialog.show(
        context,
        title: 'Deactivate ${volunteer.name}?',
        message: 'Inactive volunteers stay in history but are hidden from new duty assignments.',
        confirmLabel: 'Deactivate',
        isDestructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }

    final result = await AppErrorHelpers.runSafely(
      () => state.setVolunteerActive(volunteer.id!, nextActive),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(
        context,
        nextActive
            ? '${volunteer.name} reactivated'
            : '${volunteer.name} deactivated',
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
        final volunteer = _findVolunteer();
        if (volunteer == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Volunteer profile')),
            body: EmptyStateView(
              icon: Icons.person_off_outlined,
              title: 'Volunteer not found',
              message: 'This volunteer record may have been removed.',
              actionLabel: 'Go back',
              onAction: () => Navigator.of(context).maybePop(),
            ),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final assignedCount = state.duties
            .where((d) => d.volunteerId == volunteer.id)
            .length;
        final completedCount = state.visitHistory
            .where((h) => h.volunteerId == volunteer.id)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Volunteer profile'),
            actions: [
              if (state.canWrite)
                IconButton(
                  tooltip: 'Edit profile',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editVolunteer(context, volunteer),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          Icons.person,
                          size: 28,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppTokens.spaceLg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(volunteer.name, style: textTheme.titleLarge),
                            const SizedBox(height: AppTokens.spaceXs),
                            Chip(
                              label: Text(
                                volunteer.isActive ? 'Active' : 'Inactive',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.assignment_outlined,
                      label: 'Assigned Duties',
                      value: '$assignedCount',
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceMd),
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Completed Visits',
                      value: '$completedCount',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceMd),
              AppListItem(
                leadingIcon: Icons.phone_outlined,
                title: 'Phone',
                subtitle: volunteer.phone ?? 'Not provided',
              ),
              AppListItem(
                leadingIcon: Icons.place_outlined,
                title: 'Service area',
                subtitle: volunteer.serviceArea ?? 'Not specified',
              ),
              AppListItem(
                leadingIcon: Icons.schedule_outlined,
                title: 'Availability',
                subtitle: volunteer.availabilityNotes ?? 'Flexible',
              ),
              const SizedBox(height: AppTokens.spaceLg),
              Row(
                children: [
                  if (state.canWrite) ...[
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Edit profile',
                        icon: Icons.edit_outlined,
                        onPressed: () => _editVolunteer(context, volunteer),
                      ),
                    ),
                    const SizedBox(width: AppTokens.spaceMd),
                  ],
                  Expanded(
                    child: AppSecondaryButton(
                      label: volunteer.isActive ? 'Deactivate' : 'Reactivate',
                      icon: volunteer.isActive
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                      onPressed: state.canWrite
                          ? () => _toggleActive(context, volunteer)
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
