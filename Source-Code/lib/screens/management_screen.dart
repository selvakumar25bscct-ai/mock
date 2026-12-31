import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../models/strayspark_section.dart';
import '../providers/strayspark_state.dart';
import '../routes/app_routes.dart';
import '../theme/app_tokens.dart';
import '../utils/app_error_helpers.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_list_items.dart';
import '../widgets/reusable_cards.dart';
import '../widgets/volunteer_form_dialog.dart';

class ManagementScreen extends StatefulWidget {
  const ManagementScreen({
    super.key,
    required this.state,
    required this.section,
  });

  final StraySparkState state;
  final StraySparkSection section;

  @override
  State<ManagementScreen> createState() => _ManagementScreenState();
}

class _ManagementScreenState extends State<ManagementScreen> {
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final _searchController = TextEditingController();
  String _searchText = '';

  // Per-section filters: 'all' or a specific value
  String _volunteerFilter = 'all'; // all, active, inactive
  String _feedingPointFilter = 'all'; // all, active, inactive
  String _scheduleFilter = 'all'; // all, active, inactive
  String _supplyFilter = 'all'; // all, active, inactive
  String _dutyFilter = 'all'; // all, open, assigned, inProgress, completed, missed, cancelled
  String _supplyCategoryFilter = 'all'; // all, food, water, containers, other

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchText = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _searchBar(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: TextField(
          controller: _searchController,
          maxLength: 100,
          decoration: InputDecoration(
            hintText: 'Search $label...',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
          ),
        ),
      );

  Widget _filterChips({
    required String selectedValue,
    required void Function(String?) onChanged,
    required List<MapEntry<String, String>> items,
  }) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map(
                (item) => FilterChip(
                  label: Text(item.value),
                  selected: selectedValue == item.key,
                  onSelected: (v) => onChanged(item.key),
                ),
              )
              .toList(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      body: switch (widget.section) {
        StraySparkSection.overview => _overview(state),
        StraySparkSection.volunteers => _volunteers(state),
        StraySparkSection.feedingPoints => _feedingPoints(state),
        StraySparkSection.schedules => _schedules(state),
        StraySparkSection.duties => _duties(state),
        StraySparkSection.supplies => _supplies(state),
        StraySparkSection.history => _history(state),
      },
      floatingActionButton: _canAdd
          ? FloatingActionButton.extended(
              onPressed: _showAddDialog,
              icon: const Icon(Icons.add),
              label: Text(_addLabel),
            )
          : null,
    );
  }

  bool get _canAdd => switch (widget.section) {
    StraySparkSection.volunteers ||
    StraySparkSection.feedingPoints ||
    StraySparkSection.schedules ||
    StraySparkSection.duties ||
    StraySparkSection.supplies => true,
    _ => false,
  };

  String get _addLabel => switch (widget.section) {
    StraySparkSection.volunteers => 'Add volunteer',
    StraySparkSection.feedingPoints => 'Add feeding point',
    StraySparkSection.schedules => 'Add schedule',
    StraySparkSection.duties => 'Add duty',
    StraySparkSection.supplies => 'Add supply',
    _ => 'Add',
  };

  Widget _overview(StraySparkState state) {
    final today = DateTime.now();
    final todaySchedules = state.schedules
        .where((s) => s.isActive && s.weekday == today.weekday)
        .length;
    final pendingDuties = state.duties
        .where(
          (duty) =>
              duty.status == DutyStatus.open ||
              duty.status == DutyStatus.assigned ||
              duty.status == DutyStatus.inProgress,
        )
        .length;
    final completedDuties = state.duties
        .where((duty) => duty.status == DutyStatus.completed)
        .length;
    final lowSupplies = state.stock
        .where((item) => item.quantityOnHand <= item.lowStockAt)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text(
          'Coordinate care, together.',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Manage local feeding visits and volunteer coverage. Records stay on this device.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            MetricStatCard(
              icon: Icons.volunteer_activism_outlined,
              label: 'Volunteers',
              value: state.volunteers.where((v) => v.isActive).length.toString(),
            ),
            MetricStatCard(
              icon: Icons.place_outlined,
              label: 'Active feeding points',
              value: state.feedingPoints.where((p) => p.isActive).length.toString(),
            ),
            MetricStatCard(
              icon: Icons.calendar_month_outlined,
              label: "Today's schedules",
              value: todaySchedules.toString(),
            ),
            MetricStatCard(
              icon: Icons.assignment_outlined,
              label: 'Pending duties',
              value: pendingDuties.toString(),
            ),
            MetricStatCard(
              icon: Icons.check_circle_outline,
              label: 'Completed duties',
              value: completedDuties.toString(),
            ),
            MetricStatCard(
              icon: Icons.warning_amber_outlined,
              label: 'Low supplies',
              value: lowSupplies.toString(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.offline_bolt_outlined),
            title: const Text('Local-first storage'),
            subtitle: const Text(
              'Volunteer and location records are stored in SQLite on this device. '
              'They are not synced or backed up to a server.',
            ),
          ),
        ),
      ],
    );
  }

  Widget _volunteers(StraySparkState state) {
    final filtered = state.volunteers.where((v) {
      final matchesSearch = v.name.toLowerCase().contains(_searchText.toLowerCase());
      final matchesFilter = switch (_volunteerFilter) {
        'active' => v.isActive,
        'inactive' => !v.isActive,
        _ => true,
      };
      return matchesSearch && matchesFilter;
    }).toList();

    if (filtered.isEmpty) {
      return _empty(
        'No volunteers found',
        'Try adjusting your search or filter.',
      );
    }

    return Column(
      children: [
        _searchBar('volunteers'),
        _filterChips(
          selectedValue: _volunteerFilter,
          onChanged: (v) => setState(() => _volunteerFilter = v!),
          items: const [
            MapEntry('all', 'All'),
            MapEntry('active', 'Active'),
            MapEntry('inactive', 'Inactive'),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              for (final volunteer in filtered)
                AppListItem(
                  leadingIcon: Icons.person_outline,
                  title: volunteer.name,
                  subtitle: [
                    if (volunteer.serviceArea?.isNotEmpty == true)
                      volunteer.serviceArea!,
                    if (volunteer.phone?.isNotEmpty == true) volunteer.phone!,
                    if (volunteer.availabilityNotes?.isNotEmpty == true)
                      volunteer.availabilityNotes!,
                    if (!volunteer.isActive) 'Inactive',
                  ].join(' • '),
                  trailing: Chip(
                    label: Text(volunteer.isActive ? 'Active' : 'Inactive'),
                  ),
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.volunteerProfile,
                    arguments: volunteer.id,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _volunteerFilterChips() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _volunteerFilter == 'all',
              onSelected: (v) => setState(() => _volunteerFilter = 'all'),
            ),
            FilterChip(
              label: const Text('Active'),
              selected: _volunteerFilter == 'active',
              onSelected: (v) => setState(() => _volunteerFilter = 'active'),
            ),
            FilterChip(
              label: const Text('Inactive'),
              selected: _volunteerFilter == 'inactive',
              onSelected: (v) => setState(() => _volunteerFilter = 'inactive'),
            ),
          ],
        ),
      );

  Widget _feedingPoints(StraySparkState state) {
    final filtered = state.feedingPoints.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(_searchText.toLowerCase()) ||
          p.address.toLowerCase().contains(_searchText.toLowerCase());
      final matchesFilter = switch (_feedingPointFilter) {
        'active' => p.isActive,
        'inactive' => !p.isActive,
        _ => true,
      };
      return matchesSearch && matchesFilter;
    }).toList();

    if (filtered.isEmpty) {
      return _empty(
        'No feeding points found',
        'Try adjusting your search or filter.',
      );
    }

    return Column(
      children: [
        _searchBar('feeding points'),
        _feedingPointFilterChips(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              for (final point in filtered)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.place_outlined)),
                    title: Text(point.name),
                    subtitle: Text(
                      [
                        point.address,
                        if (point.accessNotes?.isNotEmpty == true) point.accessNotes!,
                        if (!point.isActive) 'Inactive',
                      ].join('\n'),
                    ),
                    isThreeLine: point.accessNotes?.isNotEmpty == true,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.feedingPointProfile,
                      arguments: point.id,
                    ),
                    trailing: IconButton(
                      tooltip: point.isActive ? 'Deactivate point' : 'Activate point',
                      icon: Icon(
                        point.isActive
                            ? Icons.pause_circle_outline
                            : Icons.play_circle_outline,
                      ),
                      onPressed: () => _run(
                        () => state.setFeedingPointActive(point.id!, !point.isActive),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _feedingPointFilterChips() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _feedingPointFilter == 'all',
              onSelected: (v) => setState(() => _feedingPointFilter = 'all'),
            ),
            FilterChip(
              label: const Text('Active'),
              selected: _feedingPointFilter == 'active',
              onSelected: (v) => setState(() => _feedingPointFilter = 'active'),
            ),
            FilterChip(
              label: const Text('Inactive'),
              selected: _feedingPointFilter == 'inactive',
              onSelected: (v) => setState(() => _feedingPointFilter = 'inactive'),
            ),
          ],
        ),
      );

  Widget _schedules(StraySparkState state) {
    final filtered = state.schedules.where((s) {
      final matchesSearch =
          s.title.toLowerCase().contains(_searchText.toLowerCase()) ||
          _pointName(state, s.feedingPointId)
              .toLowerCase()
              .contains(_searchText.toLowerCase());
      final matchesFilter = switch (_scheduleFilter) {
        'active' => s.isActive,
        'inactive' => !s.isActive,
        _ => true,
      };
      return matchesSearch && matchesFilter;
    }).toList();

    if (filtered.isEmpty) {
      return _empty(
        'No schedules found',
        'Try adjusting your search or filter.',
      );
    }

    return Column(
      children: [
        _searchBar('schedules'),
        _scheduleFilterChips(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              for (final schedule in filtered)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.calendar_month_outlined),
                    ),
                    title: Text(schedule.title),
                    subtitle: Text(
                      '${_pointName(state, schedule.feedingPointId)} • '
                      '${_weekdays[schedule.weekday - 1]} at ${schedule.localTime}'
                      '${schedule.isActive ? '' : ' • Inactive'}',
                    ),
                    trailing: Switch(
                      value: schedule.isActive,
                      onChanged: (active) =>
                          _run(() => state.setScheduleActive(schedule.id!, active)),
                    ),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.scheduleProfile,
                      arguments: schedule.id,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _scheduleFilterChips() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _scheduleFilter == 'all',
              onSelected: (v) => setState(() => _scheduleFilter = 'all'),
            ),
            FilterChip(
              label: const Text('Active'),
              selected: _scheduleFilter == 'active',
              onSelected: (v) => setState(() => _scheduleFilter = 'active'),
            ),
            FilterChip(
              label: const Text('Inactive'),
              selected: _scheduleFilter == 'inactive',
              onSelected: (v) => setState(() => _scheduleFilter = 'inactive'),
            ),
          ],
        ),
      );

  Widget _duties(StraySparkState state) {
    final filtered = state.duties.where((d) {
      final matchesSearch =
          _pointForDuty(state, d).toLowerCase().contains(_searchText.toLowerCase()) ||
          _volunteerName(state, d.volunteerId ?? -1)
              .toLowerCase()
              .contains(_searchText.toLowerCase()) ||
          (d.instructions ?? '')
              .toLowerCase()
              .contains(_searchText.toLowerCase());
      final matchesFilter = switch (_dutyFilter) {
        'open' => d.status == DutyStatus.open,
        'assigned' => d.status == DutyStatus.assigned,
        'inProgress' => d.status == DutyStatus.inProgress,
        'completed' => d.status == DutyStatus.completed,
        'missed' => d.status == DutyStatus.missed,
        'cancelled' => d.status == DutyStatus.cancelled,
        _ => true,
      };
      return matchesSearch && matchesFilter;
    }).toList();

    if (filtered.isEmpty) {
      return _empty(
        'No duties found',
        'Try adjusting your search or filter.',
      );
    }

    return Column(
      children: [
        _searchBar('duties'),
        _dutyFilterChips(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerRight,
            child: AppPrimaryButton(
              label: 'Assign volunteers',
              icon: Icons.assignment_turned_in,
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.dutyAssignment,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              for (final duty in filtered)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          duty.status == DutyStatus.completed
                              ? Icons.check
                              : Icons.assignment_outlined,
                        ),
                      ),
                      title: Text(_pointForDuty(state, duty)),
                      subtitle: Text(
                        '${_formatDate(duty.dueAt)} • ${_statusLabel(duty.status)}'
                        '${duty.volunteerId == null ? '' : ' • ${_volunteerName(state, duty.volunteerId!)}'}',
                      ),
                      isThreeLine: duty.instructions?.isNotEmpty == true,
                      trailing: _dutyAction(state, duty),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dutyFilterChips() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _dutyFilter == 'all',
              onSelected: (v) => setState(() => _dutyFilter = 'all'),
            ),
            FilterChip(
              label: const Text('Open'),
              selected: _dutyFilter == 'open',
              onSelected: (v) => setState(() => _dutyFilter = 'open'),
            ),
            FilterChip(
              label: const Text('Assigned'),
              selected: _dutyFilter == 'assigned',
              onSelected: (v) => setState(() => _dutyFilter = 'assigned'),
            ),
            FilterChip(
              label: const Text('In Progress'),
              selected: _dutyFilter == 'inProgress',
              onSelected: (v) => setState(() => _dutyFilter = 'inProgress'),
            ),
            FilterChip(
              label: const Text('Completed'),
              selected: _dutyFilter == 'completed',
              onSelected: (v) => setState(() => _dutyFilter = 'completed'),
            ),
            FilterChip(
              label: const Text('Missed'),
              selected: _dutyFilter == 'missed',
              onSelected: (v) => setState(() => _dutyFilter = 'missed'),
            ),
            FilterChip(
              label: const Text('Cancelled'),
              selected: _dutyFilter == 'cancelled',
              onSelected: (v) => setState(() => _dutyFilter = 'cancelled'),
            ),
          ],
        ),
      );

  Widget? _dutyAction(StraySparkState state, Duty duty) {
    switch (duty.status) {
      case DutyStatus.open:
        return TextButton(
          onPressed: () => _showClaimDialog(duty),
          child: const Text('Assign'),
        );
      case DutyStatus.assigned:
        return TextButton(
          onPressed: () => _run(
            () => state.startDuty(
              dutyId: duty.id!,
              volunteerId: duty.volunteerId!,
            ),
          ),
          child: const Text('Start'),
        );
      case DutyStatus.inProgress:
        return TextButton(
          onPressed: () => _showCompletionDialog(state, duty),
          child: const Text('Complete'),
        );
      case DutyStatus.completed:
      case DutyStatus.missed:
      case DutyStatus.cancelled:
        return null;
    }
  }

  Widget _supplies(StraySparkState state) {
    final filtered = state.supplies.where((s) {
      final matchesSearch =
          s.name.toLowerCase().contains(_searchText.toLowerCase()) ||
          s.category.toLowerCase().contains(_searchText.toLowerCase());
      final matchesActive = switch (_supplyFilter) {
        'active' => s.isActive,
        'inactive' => !s.isActive,
        _ => true,
      };
      final matchesCategory = _supplyCategoryFilter == 'all' ||
          s.category == _supplyCategoryFilter;
      return matchesSearch && matchesActive && matchesCategory;
    }).toList();

    if (filtered.isEmpty) {
      return _empty(
        'No supplies found',
        'Try adjusting your search or filter.',
      );
    }

    return Column(
      children: [
        _searchBar('supplies'),
        _supplyFilterChips(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              for (final supply in filtered)
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.inventory_2_outlined),
                        ),
                        title: Text(supply.name),
                        subtitle: Text(
                          '${supply.category} • ${supply.unit}${supply.isActive ? '' : ' • Inactive'}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Record stock at a feeding point',
                              icon: const Icon(Icons.add_box_outlined),
                              onPressed: () => _showStockDialog(supply: supply),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.supplyProfile,
                          arguments: supply.id,
                        ),
                      ),
                      for (final item in state.stock.where(
                        (stock) => stock.supplyId == supply.id,
                      ))
                        ListTile(
                          dense: true,
                          leading: Icon(
                            item.quantityOnHand <= item.lowStockAt
                                ? Icons.warning_amber_outlined
                                : Icons.inventory_outlined,
                          ),
                          title: Text(item.feedingPointName),
                          subtitle: Text(
                            '${item.quantityOnHand} ${item.unit} on hand'
                            '${item.quantityOnHand <= item.lowStockAt ? ' • Low stock' : ''}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Update stock',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _showStockDialog(
                              supply: supply,
                              pointId: item.feedingPointId,
                              quantity: item.quantityOnHand,
                              lowStockAt: item.lowStockAt,
                            ),
                          ),
                        ),
                      if (state.stock.every((stock) => stock.supplyId != supply.id))
                        const ListTile(
                          dense: true,
                          title: Text('No feeding-point stock recorded'),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _supplyFilterChips() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _supplyFilter == 'all',
                    onSelected: (v) => setState(() => _supplyFilter = 'all'),
                  ),
                  FilterChip(
                    label: const Text('Active'),
                    selected: _supplyFilter == 'active',
                    onSelected: (v) => setState(() => _supplyFilter = 'active'),
                  ),
                  FilterChip(
                    label: const Text('Inactive'),
                    selected: _supplyFilter == 'inactive',
                    onSelected: (v) => setState(() => _supplyFilter = 'inactive'),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text('Category:'),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _supplyCategoryFilter == 'all',
                  onSelected: (v) => setState(() => _supplyCategoryFilter = 'all'),
                ),
                FilterChip(
                  label: const Text('Food'),
                  selected: _supplyCategoryFilter == 'food',
                  onSelected: (v) => setState(() => _supplyCategoryFilter = 'food'),
                ),
                FilterChip(
                  label: const Text('Water'),
                  selected: _supplyCategoryFilter == 'water',
                  onSelected: (v) => setState(() => _supplyCategoryFilter = 'water'),
                ),
                FilterChip(
                  label: const Text('Containers'),
                  selected: _supplyCategoryFilter == 'containers',
                  onSelected: (v) =>
                      setState(() => _supplyCategoryFilter = 'containers'),
                ),
                FilterChip(
                  label: const Text('Other'),
                  selected: _supplyCategoryFilter == 'other',
                  onSelected: (v) => setState(() => _supplyCategoryFilter = 'other'),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _history(StraySparkState state) {
    final filtered = state.duties.where((d) {
      final matchesSearch =
          _pointForDuty(state, d).toLowerCase().contains(_searchText.toLowerCase()) ||
          _volunteerName(state, d.volunteerId ?? -1)
              .toLowerCase()
              .contains(_searchText.toLowerCase()) ||
          (d.instructions ?? '')
              .toLowerCase()
              .contains(_searchText.toLowerCase());
      final matchesFilter = switch (_historyFilter) {
        'completed' => d.status == DutyStatus.completed,
        'missed' => d.status == DutyStatus.missed,
        'cancelled' => d.status == DutyStatus.cancelled,
        'open' => d.status == DutyStatus.open,
        'assigned' => d.status == DutyStatus.assigned,
        'inProgress' => d.status == DutyStatus.inProgress,
        'pending' =>
            d.status == DutyStatus.open ||
            d.status == DutyStatus.assigned ||
            d.status == DutyStatus.inProgress,
        _ => true,
      };
      return matchesSearch && matchesFilter;
    }).toList()..sort((a, b) => b.dueAt.compareTo(a.dueAt));

    if (filtered.isEmpty) {
      return _empty(
        'No activities found',
        'Try adjusting your search or filter.',
      );
    }

    return Column(
      children: [
        _searchBar('history'),
        _historyFilterChips(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              for (final duty in filtered)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        duty.status == DutyStatus.completed
                            ? Icons.check_circle
                            : duty.status == DutyStatus.missed ||
                                duty.status == DutyStatus.cancelled
                                ? Icons.cancel
                                : Icons.access_time,
                      ),
                    ),
                    title: Text(_pointForDuty(state, duty)),
                    subtitle: Text(
                      '${duty.volunteerId == null ? 'Unassigned' : _volunteerName(state, duty.volunteerId!)} • '
                      '${_formatDate(duty.dueAt)} • ${_statusLabel(duty.status)}'
                      '${duty.instructions?.isNotEmpty == true ? '\n${duty.instructions}' : ''}',
                    ),
                    isThreeLine: duty.instructions?.isNotEmpty == true,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _historyFilter = 'all'; // all, completed, missed, cancelled, open, assigned, inProgress

  Widget _historyFilterChips() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _historyFilter == 'all',
              onSelected: (v) => setState(() => _historyFilter = 'all'),
            ),
            FilterChip(
              label: const Text('Completed'),
              selected: _historyFilter == 'completed',
              onSelected: (v) => setState(() => _historyFilter = 'completed'),
            ),
            FilterChip(
              label: const Text('Pending'),
              selected: _historyFilter == 'open' ||
                  _historyFilter == 'assigned' ||
                  _historyFilter == 'inProgress',
              onSelected: (v) => setState(() => _historyFilter = 'pending'),
            ),
            FilterChip(
              label: const Text('Missed'),
              selected: _historyFilter == 'missed',
              onSelected: (v) => setState(() => _historyFilter = 'missed'),
            ),
            FilterChip(
              label: const Text('Cancelled'),
              selected: _historyFilter == 'cancelled',
              onSelected: (v) => setState(() => _historyFilter = 'cancelled'),
            ),
          ],
        ),
      );

  Widget _empty(String title, String detail) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pets_outlined, size: 44),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(detail, textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  String _pointName(StraySparkState state, int id) =>
      state.feedingPoints
          .where((point) => point.id == id)
          .map((point) => point.name)
          .firstOrNull ??
      'Unknown feeding point';

  String _volunteerName(StraySparkState state, int id) =>
      state.volunteers
          .where((volunteer) => volunteer.id == id)
          .map((volunteer) => volunteer.name)
          .firstOrNull ??
      'Unknown volunteer';

  String _pointForDuty(StraySparkState state, Duty duty) {
    final schedule = state.schedules
        .where((item) => item.id == duty.scheduleId)
        .firstOrNull;
    return schedule == null
        ? 'Unknown schedule'
        : _pointName(state, schedule.feedingPointId);
  }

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
    return '${_weekdays[local.weekday - 1]} ${local.month}/${local.day} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _run(Future<void> Function() operation) async {
    try {
      await operation();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Saved')));
      }
    } on StateError catch (error) {
      _showError(error.message);
    } on Exception catch (error) {
      _showError(error.toString());
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showAddDialog() async {
    switch (widget.section) {
      case StraySparkSection.volunteers:
        await _showVolunteerDialog();
      case StraySparkSection.feedingPoints:
        await _showFeedingPointDialog();
      case StraySparkSection.schedules:
        await _showScheduleDialog();
      case StraySparkSection.duties:
        await _showDutyDialog();
      case StraySparkSection.supplies:
        await _showSupplyDialog();
      case StraySparkSection.overview:
      case StraySparkSection.history:
        return;
    }
  }

  Future<void> _showVolunteerDialog() async {
    final volunteer = await VolunteerFormDialog.show(context);
    if (volunteer == null || !mounted) return;
    final result = await AppErrorHelpers.runSafely(
      () => widget.state.addVolunteer(volunteer),
    );
    if (!mounted) return;
    if (result.isSuccess) {
      AppSnackbars.showSuccess(context, 'Registered ${volunteer.name}');
    } else {
      AppSnackbars.showError(context, result.errorMessage!);
    }
  }

  Future<void> _showFeedingPointDialog() async {
    final name = TextEditingController();
    final address = TextEditingController();
    final access = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add feeding point'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(name, 'Point name', required: true, maxLength: 100),
                _field(address, 'Address or landmark', required: true, maxLength: 200),
                _field(access, 'Safe access notes', maxLength: 500),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final point = FeedingPoint(
                name: name.text,
                address: address.text,
                accessNotes: _nullable(access.text),
              );
              Navigator.pop(dialogContext);
              _run(() async {
                await widget.state.addFeedingPoint(point);
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    name.dispose();
    address.dispose();
    access.dispose();
  }

  Future<void> _showSupplyDialog() async {
    final name = TextEditingController();
    final unit = TextEditingController(text: 'kg');
    final formKey = GlobalKey<FormState>();
    var category = 'food';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add supply'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(name, 'Supply name', required: true, maxLength: 100),
                _field(unit, 'Unit (kg, bags, litres...)', required: true, maxLength: 20),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'food', child: Text('Food')),
                    DropdownMenuItem(value: 'water', child: Text('Water')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => category = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final supply = Supply(
                  name: name.text,
                  unit: unit.text,
                  category: category,
                );
                Navigator.pop(dialogContext);
                _run(() async {
                  await widget.state.addSupply(supply);
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    unit.dispose();
  }

  Future<void> _showScheduleDialog() async {
    final activePoints = widget.state.feedingPoints
        .where((point) => point.isActive)
        .toList();
    if (activePoints.isEmpty) {
      _showError('Add an active feeding point before creating a schedule.');
      return;
    }
    final title = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var pointId = activePoints.first.id!;
    var selectedDate = DateTime.now();
    var selectedTime = const TimeOfDay(hour: 9, minute: 0);

    Future<void> pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ),
        lastDate: DateTime(DateTime.now().year + 2),
      );
      if (picked != null && context.mounted) {
        selectedDate = picked;
      }
    }

    Future<void> pickTime() async {
      final picked = await showTimePicker(
        context: context,
        initialTime: selectedTime,
      );
      if (picked != null && context.mounted) {
        selectedTime = picked;
      }
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add schedule'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(title, 'Schedule name', required: true, maxLength: 100),
                  const SizedBox(height: AppTokens.spaceMd),
                  DropdownButtonFormField<int>(
                    initialValue: pointId,
                    decoration: const InputDecoration(
                      labelText: 'Feeding point',
                    ),
                    items: [
                      for (final point in activePoints)
                        DropdownMenuItem(
                          value: point.id,
                          child: Text(point.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => pointId = value);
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
                    subtitle: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                    ),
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
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final schedule = FeedingSchedule(
                  feedingPointId: pointId,
                  title: title.text.trim(),
                  weekday: selectedDate.weekday,
                  localTime:
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                  startsOn: selectedDate,
                  endsOn: null,
                  isActive: true,
                );
                Navigator.pop(dialogContext);
                _run(() async {
                  await widget.state.addSchedule(schedule);
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    title.dispose();
  }

  Future<void> _showDutyDialog() async {
    final schedules = widget.state.schedules
        .where((schedule) => schedule.isActive)
        .toList();
    final volunteers = widget.state.volunteers
        .where((volunteer) => volunteer.isActive)
        .toList();
    if (schedules.isEmpty) {
      _showError('Add an active schedule before creating a duty.');
      return;
    }
    final instructions = TextEditingController();
    var scheduleId = schedules.first.id!;
    int? volunteerId;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create feeding duty'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: scheduleId,
                  decoration: const InputDecoration(labelText: 'Schedule'),
                  items: [
                    for (final schedule in schedules)
                      DropdownMenuItem(
                        value: schedule.id,
                        child: Text(
                          '${schedule.title} • ${_pointName(widget.state, schedule.feedingPointId)}',
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => scheduleId = value);
                  },
                ),
                DropdownButtonFormField<int?>(
                  initialValue: volunteerId,
                  decoration: const InputDecoration(
                    labelText: 'Volunteer (optional)',
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Leave open'),
                    ),
                    for (final volunteer in volunteers)
                      DropdownMenuItem<int?>(
                        value: volunteer.id,
                        child: Text(volunteer.name),
                      ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => volunteerId = value),
                ),
                _field(instructions, 'Duty instructions', maxLength: 500),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final schedule = schedules.firstWhere(
                  (item) => item.id == scheduleId,
                );
                DateTime dueAt;
                try {
                  dueAt = _nextOccurrence(schedule);
                } on StateError catch (error) {
                  _showError(error.message.toString());
                  return;
                }
                final duty = Duty(
                  scheduleId: scheduleId,
                  volunteerId: volunteerId,
                  dueAt: dueAt,
                  status: volunteerId == null
                      ? DutyStatus.open
                      : DutyStatus.assigned,
                  instructions: _nullable(instructions.text),
                );
                Navigator.pop(dialogContext);
                _run(() async {
                  await widget.state.addDuty(duty);
                });
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    instructions.dispose();
  }

  Future<void> _showClaimDialog(Duty duty) async {
    final volunteers = widget.state.volunteers
        .where((volunteer) => volunteer.isActive)
        .toList();
    if (volunteers.isEmpty) {
      _showError('Add an active volunteer before assigning this duty.');
      return;
    }
    var volunteerId = volunteers.first.id!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Assign duty'),
          content: DropdownButtonFormField<int>(
            initialValue: volunteerId,
            decoration: const InputDecoration(labelText: 'Volunteer'),
            items: [
              for (final volunteer in volunteers)
                DropdownMenuItem(
                  value: volunteer.id,
                  child: Text(volunteer.name),
                ),
            ],
            onChanged: (value) {
              if (value != null) setDialogState(() => volunteerId = value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _run(
                  () => widget.state.assignVolunteerToDuty(
                    dutyId: duty.id!,
                    volunteerId: volunteerId,
                  ),
                );
              },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showStockDialog({
    Supply? supply,
    int? pointId,
    double quantity = 0,
    double lowStockAt = 0,
  }) async {
    final points = widget.state.feedingPoints
        .where((point) => point.isActive)
        .toList();
    final supplies = widget.state.supplies
        .where((item) => item.isActive)
        .toList();
    if (points.isEmpty || supplies.isEmpty) {
      _showError(
        'Add an active feeding point and supply before recording stock.',
      );
      return;
    }
    var selectedPointId = pointId ?? points.first.id!;
    var selectedSupplyId = supply?.id ?? supplies.first.id!;
    final existing = widget.state.stock.where(
      (item) =>
          item.feedingPointId == selectedPointId &&
          item.supplyId == selectedSupplyId,
    );
    final quantityController = TextEditingController(
      text: existing.isEmpty ? '$quantity' : '${existing.first.quantityOnHand}',
    );
    final lowController = TextEditingController(
      text: existing.isEmpty ? '$lowStockAt' : '${existing.first.lowStockAt}',
    );
    final formKey = GlobalKey<FormState>();
    void syncStockFields() {
      final matches = widget.state.stock.where(
        (item) =>
            item.feedingPointId == selectedPointId &&
            item.supplyId == selectedSupplyId,
      );
      quantityController.text = matches.isEmpty
          ? '0'
          : '${matches.first.quantityOnHand}';
      lowController.text = matches.isEmpty
          ? '0'
          : '${matches.first.lowStockAt}';
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Set feeding-point stock'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedPointId,
                  decoration: const InputDecoration(labelText: 'Feeding point'),
                  items: [
                    for (final point in points)
                      DropdownMenuItem(
                        value: point.id,
                        child: Text(point.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedPointId = value);
                      syncStockFields();
                    }
                  },
                ),
                if (supply == null)
                  DropdownButtonFormField<int>(
                    initialValue: selectedSupplyId,
                    decoration: const InputDecoration(labelText: 'Supply'),
                    items: [
                      for (final item in supplies)
                        DropdownMenuItem(
                          value: item.id,
                          child: Text(item.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedSupplyId = value);
                        syncStockFields();
                      }
                    },
                  ),
                _field(
                  quantityController,
                  'Quantity on hand',
                  required: true,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _nonNegativeNumber,
                  maxLength: 20,
                ),
                _field(
                  lowController,
                  'Low-stock threshold',
                  required: true,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _nonNegativeNumber,
                  maxLength: 20,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext);
                _run(
                  () => widget.state.setStock(
                    feedingPointId: selectedPointId,
                    supplyId: selectedSupplyId,
                    quantityOnHand: double.parse(quantityController.text),
                    lowStockAt: double.parse(lowController.text),
                  ),
                );
              },
              child: const Text('Save stock'),
            ),
          ],
        ),
      ),
    );
    quantityController.dispose();
    lowController.dispose();
  }

  Future<void> _showCompletionDialog(StraySparkState state, Duty duty) async {
    final animalCount = TextEditingController();
    final foodNotes = TextEditingController();
    final waterNotes = TextEditingController();
    final observations = TextEditingController();
    final pointId = _scheduleForDuty(state, duty)?.feedingPointId;
    final stock = state.stock
        .where((item) => item.feedingPointId == pointId)
        .toList();
    final usageControllers = {
      for (final item in stock) item.supplyId: TextEditingController(text: '0'),
    };
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Complete feeding visit'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  animalCount,
                  'Animals seen (optional)',
                  keyboard: TextInputType.number,
                  maxLength: 10,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) return null;
                    final count = int.tryParse(value!.trim());
                    return count != null && count >= 0
                        ? null
                        : 'Enter a whole number 0 or greater';
                  },
                ),
                _field(foodNotes, 'Food provided / notes', maxLength: 500),
                _field(waterNotes, 'Water provided / notes', maxLength: 500),
                _field(observations, 'Animal or safety observations', maxLength: 1000),
                for (final item in stock)
                  _field(
                    usageControllers[item.supplyId]!,
                    '${item.supplyName} used (${item.unit}); ${item.quantityOnHand} on hand',
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: _nonNegativeNumber,
                    maxLength: 20,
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
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final suppliesUsed = [
                for (final item in stock)
                  if (double.parse(usageControllers[item.supplyId]!.text) > 0)
                    SupplyUse(
                      supplyId: item.supplyId,
                      quantity: double.parse(
                        usageControllers[item.supplyId]!.text,
                      ),
                    ),
              ];
              Navigator.pop(dialogContext);
              _run(
                () => state.completeDuty(
                  dutyId: duty.id!,
                  animalCount: animalCount.text.trim().isEmpty
                      ? null
                      : int.parse(animalCount.text.trim()),
                  completedAt: DateTime.now(),
                  foodNotes: _nullable(foodNotes.text),
                  waterNotes: _nullable(waterNotes.text),
                  observations: _nullable(observations.text),
                  suppliesUsed: suppliesUsed,
                ),
              );
            },
            child: const Text('Save visit'),
          ),
        ],
      ),
    );
    animalCount.dispose();
    foodNotes.dispose();
    waterNotes.dispose();
    observations.dispose();
    for (final controller in usageControllers.values) {
      controller.dispose();
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    int? maxLength,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator:
          validator ??
          (required
              ? (value) => (value ?? '').trim().isEmpty ? 'Required' : null
              : null),
    ),
  );

  String? _nonNegativeNumber(String? value) {
    final number = double.tryParse((value ?? '').trim());
    return number != null && number >= 0 ? null : 'Enter a number 0 or greater';
  }

  String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();

  DateTime _nextOccurrence(FeedingSchedule schedule) {
    final parts = schedule.localTime.split(':').map(int.parse).toList();
    final now = DateTime.now();
    var due = DateTime(
      now.year,
      now.month,
      now.day + (schedule.weekday - now.weekday + 7) % 7,
      parts[0],
      parts[1],
    );
    if (!due.isAfter(now)) due = due.add(const Duration(days: 7));
    while (DateTime(due.year, due.month, due.day).isBefore(
      DateTime(
        schedule.startsOn.year,
        schedule.startsOn.month,
        schedule.startsOn.day,
      ),
    )) {
      due = due.add(const Duration(days: 7));
    }
    if (schedule.endsOn != null &&
        DateTime(due.year, due.month, due.day).isAfter(
          DateTime(
            schedule.endsOn!.year,
            schedule.endsOn!.month,
            schedule.endsOn!.day,
          ),
        )) {
      throw StateError(
        'This schedule has no upcoming occurrence within its date range.',
      );
    }
    return due;
  }

  FeedingSchedule? _scheduleForDuty(StraySparkState state, Duty duty) =>
      state.schedules.where((item) => item.id == duty.scheduleId).firstOrNull;
}
