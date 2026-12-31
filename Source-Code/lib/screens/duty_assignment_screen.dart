import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../providers/strayspark_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_feedback.dart';

/// Screen for assigning volunteers to duties, with duplicate and time-conflict
/// prevention. A volunteer cannot be assigned to two duties on the same day.
class DutyAssignmentScreen extends StatefulWidget {
  const DutyAssignmentScreen({
    super.key,
    required this.state,
  });

  final StraySparkState state;

  @override
  State<DutyAssignmentScreen> createState() => _DutyAssignmentScreenState();
}

class _DutyAssignmentScreenState extends State<DutyAssignmentScreen> {
  String? _filterStatus;

  List<Duty> _filteredDuties(StraySparkState state) {
    final duties = state.duties;
    if (_filterStatus == null) return duties;
    return duties.where((d) => d.status.value == _filterStatus).toList();
  }

  Future<void> _assignVolunteer(Duty duty) async {
    final volunteers = widget.state.volunteers
        .where((v) => v.isActive)
        .toList();
    if (volunteers.isEmpty) {
      if (!mounted) return;
      AppSnackbars.showError(
        context,
        'Add an active volunteer before assigning duties.',
      );
      return;
    }

    int? selectedVolunteerId = duty.volunteerId;

    final saved = await showDialog<bool?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_dutyLabel(duty)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_pointName(widget.state, _scheduleForDuty(widget.state, duty)?.feedingPointId ?? 0)} • '
              '${_formatDate(duty.dueAt)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppTokens.spaceMd),
            const Text('Volunteer'),
            const SizedBox(height: AppTokens.spaceXs),
            DropdownButtonFormField<int?>(
              initialValue: selectedVolunteerId,
              decoration: const InputDecoration(labelText: 'Select volunteer'),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Unassigned'),
                ),
                for (final volunteer in volunteers)
                  DropdownMenuItem<int?>(
                    value: volunteer.id,
                    child: _VolunteerChoice(
                      volunteer: volunteer,
                      duty: duty,
                      allDuties: widget.state.duties,
                    ),
                  ),
              ],
              onChanged: (value) {
                selectedVolunteerId = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (saved != true) return;

    try {
      if (selectedVolunteerId == null) {
        // Unassign: clear volunteer and reopen the duty.
        await widget.state.updateDuty(
          duty.id!,
          Duty(
            id: duty.id,
            scheduleId: duty.scheduleId,
            volunteerId: null,
            dueAt: duty.dueAt,
            status: DutyStatus.open,
            instructions: duty.instructions,
          ),
        );
        if (!mounted) return;
        AppSnackbars.showSuccess(context, 'Volunteer unassigned');
      } else {
        await widget.state.assignVolunteerToDuty(
          dutyId: duty.id!,
          volunteerId: selectedVolunteerId!,
        );
        if (!mounted) return;
        AppSnackbars.showSuccess(context, 'Assigned to volunteer');
      }
    } on StateError catch (error) {
      if (!mounted) return;
      AppSnackbars.showError(context, error.message);
    } on Exception catch (error) {
      if (!mounted) return;
      AppSnackbars.showError(context, error.toString());
    }
  }

  String _dutyLabel(Duty duty) {
    final schedule = _scheduleForDuty(widget.state, duty);
    if (schedule == null) return 'Duty';
    return '${schedule.title} • ${_pointName(widget.state, schedule.feedingPointId)}';
  }

  FeedingSchedule? _scheduleForDuty(StraySparkState state, Duty duty) =>
      state.schedules.where((item) => item.id == duty.scheduleId).firstOrNull;

  String _pointName(StraySparkState state, int id) =>
      state.feedingPoints
          .where((point) => point.id == id)
          .map((point) => point.name)
          .firstOrNull ??
      'Unknown feeding point';

  String _statusLabel(DutyStatus status) => switch (status) {
    DutyStatus.open => 'Open',
    DutyStatus.assigned => 'Assigned',
    DutyStatus.inProgress => 'In progress',
    DutyStatus.completed => 'Completed',
    DutyStatus.missed => 'Missed',
    DutyStatus.cancelled => 'Cancelled',
  };

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.month}/${local.day} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String _volunteerName(StraySparkState state, int id) =>
      state.volunteers
          .where((volunteer) => volunteer.id == id)
          .map((volunteer) => volunteer.name)
          .firstOrNull ??
      'Unknown volunteer';

  @override
  Widget build(BuildContext context) {
    if (!widget.state.canWrite) {
      return Scaffold(
        appBar: AppBar(title: Text('Duty Assignment')),
        body: Center(
          child: Text(
            'You do not have permission to assign duties.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assign volunteers to duties'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            child: Row(
              children: [
                const Text('Filter: '),
                const SizedBox(width: AppTokens.spaceSm),
                DropdownButton<String?>(
                  value: _filterStatus,
                  hint: const Text('All duties'),
                  items: const [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All duties'),
                    ),
                    DropdownMenuItem<String?>(
                      value: 'open',
                      child: Text('Open (unassigned)'),
                    ),
                    DropdownMenuItem<String?>(
                      value: 'assigned',
                      child: Text('Assigned'),
                    ),
                    DropdownMenuItem<String?>(
                      value: 'in_progress',
                      child: Text('In progress'),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _filterStatus = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: widget.state,
              builder: (context, _) {
                final duties = _filteredDuties(widget.state);
                if (duties.isEmpty) {
                  return const Center(child: Text('No duties found.'));
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  children: [
                    for (final duty in duties)
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(
                              duty.status == DutyStatus.completed
                                  ? Icons.check
                                  : Icons.assignment_outlined,
                            ),
                          ),
                          title: Text(_dutyLabel(duty)),
                          subtitle: Text(
                            '${_formatDate(duty.dueAt)} • ${_statusLabel(duty.status)}'
                            '${duty.volunteerId == null ? '' : ' • ${_volunteerName(widget.state, duty.volunteerId!)}'}',
                          ),
                          trailing: duty.status == DutyStatus.completed ||
                                  duty.status == DutyStatus.missed ||
                                  duty.status == DutyStatus.cancelled
                              ? null
                              : AppPrimaryButton(
                                  label: duty.volunteerId == null
                                      ? 'Assign'
                                      : 'Reassign',
                                  onPressed: () => _assignVolunteer(duty),
                                  backgroundColor: duty.volunteerId == null
                                      ? null
                                      : Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHighest,
                                ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A single volunteer choice in the assignment dropdown. Shows a conflict
/// badge when the volunteer already has a duty on the same day.
class _VolunteerChoice extends StatelessWidget {
  const _VolunteerChoice({
    required this.volunteer,
    required this.duty,
    required this.allDuties,
  });

  final Volunteer volunteer;
  final Duty duty;
  final List<Duty> allDuties;

  bool get _hasConflict {
    return allDuties.any((other) {
      if (other.id == duty.id || other.volunteerId != volunteer.id) {
        return false;
      }
      final status = other.status;
      if (status == DutyStatus.completed ||
          status == DutyStatus.missed ||
          status == DutyStatus.cancelled) {
        return false;
      }
      return _sameDay(other.dueAt, duty.dueAt);
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DropdownMenuItem<int?>(
      value: volunteer.id,
      child: Row(
        children: [
          if (_hasConflict)
            Icon(Icons.warning_amber_outlined,
                size: 16, color: colors.error),
          if (_hasConflict) const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(volunteer.name),
                if (_hasConflict)
                  Text(
                    'Conflict: already on duty this day',
                    style: TextStyle(
                      color: colors.error,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
