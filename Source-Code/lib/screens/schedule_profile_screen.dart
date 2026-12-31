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

/// Dedicated profile screen for viewing, editing, and deactivating a feeding schedule.
class ScheduleProfileScreen extends StatelessWidget {
  const ScheduleProfileScreen({
    super.key,
    required this.state,
    required this.scheduleId,
  });

  final StraySparkState state;
  final int scheduleId;

  FeedingSchedule? _findSchedule() {
    for (final s in state.schedules) {
      if (s.id == scheduleId) return s;
    }
    return null;
  }

  Future<void> _editSchedule(BuildContext context, FeedingSchedule schedule) async {
    final activePoints = state.feedingPoints
        .where((point) => point.isActive)
        .toList();
    if (activePoints.isEmpty) {
      AppSnackbars.showError(
        context,
        'Add an active feeding point before editing a schedule.',
      );
      return;
    }

    final title = TextEditingController(text: schedule.title);
    var pointId = schedule.feedingPointId;
    var selectedDate = schedule.startsOn;
    var selectedTime = schedule.localTime;
    final formKey = GlobalKey<FormState>();

    Future<void> pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(DateTime.now().year, DateTime.now().month,
            DateTime.now().day),
        lastDate: DateTime(DateTime.now().year + 2),
      );
      if (picked != null && context.mounted) {
        selectedDate = picked;
      }
    }

    Future<void> pickTime() async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: int.parse(selectedTime.split(':')[0]),
          minute: int.parse(selectedTime.split(':')[1]),
        ),
      );
      if (picked != null && context.mounted) {
        selectedTime =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      }
    }

    final updated = await showDialog<FeedingSchedule?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Edit schedule'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: title,
                    label: 'Schedule name',
                    prefixIcon: Icons.schedule_outlined,
                    maxLength: 100,
                    validator: (v) =>
                        AppValidators.safeText(v, maxLength: 100, fieldName: 'Name'),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  DropdownButtonFormField<int>(
                    initialValue: pointId,
                    decoration: const InputDecoration(
                      labelText: 'Feeding point',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                    items: [
                      for (final point in activePoints)
                        DropdownMenuItem(
                          value: point.id,
                          child: Text(point.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => pointId = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Date'),
                    subtitle: Text(
                      '${selectedDate.year}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: pickDate,
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  ListTile(
                    leading: const Icon(Icons.access_time_outlined),
                    title: const Text('Time'),
                    subtitle: Text(selectedTime),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: pickTime,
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
                Navigator.pop(dialogContext, FeedingSchedule(
                  id: schedule.id,
                  feedingPointId: pointId,
                  title: title.text.trim(),
                  weekday: selectedDate.weekday,
                  localTime: selectedTime,
                  startsOn: selectedDate,
                  endsOn: null,
                  isActive: schedule.isActive,
                ));
              },
            ),
          ],
        ),
      ),
    );

    title.dispose();

    if (updated == null || !context.mounted) return;

    final result = await AppErrorHelpers.runSafely(
      () => state.updateSchedule(schedule.id!, updated),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(context, 'Updated ${updated.title}');
    } else {
      AppSnackbars.showError(context, result.errorMessage!);
    }
  }

  Future<void> _toggleActive(BuildContext context, FeedingSchedule schedule) async {
    final nextActive = !schedule.isActive;
    if (!nextActive) {
      final confirmed = await AppConfirmDialog.show(
        context,
        title: 'Deactivate ${schedule.title}?',
        message:
            'Inactive schedules stay in records but are hidden from new duty assignments.',
        confirmLabel: 'Deactivate',
        isDestructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }

    final result = await AppErrorHelpers.runSafely(
      () => state.setScheduleActive(schedule.id!, nextActive),
    );
    if (!context.mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(
        context,
        nextActive
            ? '${schedule.title} reactivated'
            : '${schedule.title} deactivated',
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
        final schedule = _findSchedule();
        if (schedule == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Schedule')),
            body: EmptyStateView(
              icon: Icons.schedule_outlined,
              title: 'Schedule not found',
              message: 'This schedule record may have been removed.',
              actionLabel: 'Go back',
              onAction: () => Navigator.of(context).maybePop(),
            ),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final pointName = _pointName(state, schedule.feedingPointId);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Schedule'),
            actions: [
              if (state.canWrite)
                IconButton(
                  tooltip: 'Edit schedule',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editSchedule(context, schedule),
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
                              Icons.schedule,
                              size: 28,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: AppTokens.spaceLg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(schedule.title, style: textTheme.titleLarge),
                                const SizedBox(height: AppTokens.spaceXs),
                                Chip(
                                  label: Text(
                                    schedule.isActive ? 'Active' : 'Inactive',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      AppListItem(
                        leadingIcon: Icons.place_outlined,
                        title: 'Feeding point',
                        subtitle: pointName,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      AppListItem(
                        leadingIcon: Icons.calendar_today_outlined,
                        title: 'Date',
                        subtitle:
                            '${schedule.startsOn.year}/${schedule.startsOn.month.toString().padLeft(2, '0')}/${schedule.startsOn.day.toString().padLeft(2, '0')}',
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      AppListItem(
                        leadingIcon: Icons.access_time_outlined,
                        title: 'Time',
                        subtitle: schedule.localTime,
                      ),
                      const SizedBox(height: AppTokens.spaceLg),
                      Row(
                        children: [
                          if (state.canWrite) ...[
                            Expanded(
                              child: AppPrimaryButton(
                                label: 'Edit schedule',
                                icon: Icons.edit_outlined,
                                onPressed: () => _editSchedule(context, schedule),
                              ),
                            ),
                            const SizedBox(width: AppTokens.spaceMd),
                          ],
                          Expanded(
                            child: AppSecondaryButton(
                              label:
                                  schedule.isActive ? 'Deactivate' : 'Reactivate',
                              icon: schedule.isActive
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              onPressed: state.canWrite
                                  ? () => _toggleActive(context, schedule)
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

  String _pointName(StraySparkState state, int id) =>
      state.feedingPoints
          .where((point) => point.id == id)
          .map((point) => point.name)
          .firstOrNull ??
      'Unknown feeding point';
}
