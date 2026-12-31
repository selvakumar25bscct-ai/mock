import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../providers/strayspark_state.dart';
import '../widgets/app_list_items.dart';

/// History of all feeding duties, showing feeding point, volunteer, date,
/// and status (completed, pending, missed).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.state,
  });

  final StraySparkState state;

  String _statusLabel(DutyStatus status) => switch (status) {
    DutyStatus.completed => 'Completed',
    DutyStatus.missed => 'Missed',
    DutyStatus.cancelled => 'Cancelled',
    DutyStatus.open => 'Pending',
    DutyStatus.assigned => 'Pending',
    DutyStatus.inProgress => 'Pending',
  };

  Color _statusColor(DutyStatus status) {
    switch (status) {
      case DutyStatus.completed:
        return Colors.green;
      case DutyStatus.missed:
      case DutyStatus.cancelled:
        return Colors.red;
      case DutyStatus.open:
      case DutyStatus.assigned:
      case DutyStatus.inProgress:
        return Colors.amber;
    }
  }

  IconData _statusIcon(DutyStatus status) => switch (status) {
    DutyStatus.completed => Icons.check_circle,
    DutyStatus.missed => Icons.cancel,
    DutyStatus.cancelled => Icons.cancel,
    DutyStatus.open => Icons.access_time,
    DutyStatus.assigned => Icons.access_time,
    DutyStatus.inProgress => Icons.play_circle,
  };

  String _pointName(int id) =>
      state.feedingPoints
          .where((point) => point.id == id)
          .map((point) => point.name)
          .firstOrNull ??
      'Unknown feeding point';

  String _volunteerName(int? id) {
    if (id == null) return 'Unassigned';
    return state.volunteers
        .where((volunteer) => volunteer.id == id)
        .map((volunteer) => volunteer.name)
        .firstOrNull ??
        'Unknown volunteer';
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.month}/${local.day}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final duties = [...state.duties]..sort(
          (a, b) => b.dueAt.compareTo(a.dueAt),
        );

        if (duties.isEmpty) {
          return const Center(child: Text('No activities yet.'));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            for (final duty in duties)
              Card(
                child: AppListItem(
                  leadingIcon: _statusIcon(duty.status),
                  title: _pointName(
                    _scheduleForDuty(duty)?.feedingPointId ?? 0,
                  ),
                  subtitle: [
                    _volunteerName(duty.volunteerId),
                    _formatDate(duty.dueAt),
                    if (duty.instructions?.isNotEmpty == true)
                      duty.instructions!,
                  ].join(' • '),
                  trailing: Chip(
                    label: Text(_statusLabel(duty.status)),
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(duty.status),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  FeedingSchedule? _scheduleForDuty(Duty duty) =>
      state.schedules.where((item) => item.id == duty.scheduleId).firstOrNull;
}
