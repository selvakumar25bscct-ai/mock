import 'package:material_ui/material_ui.dart';

enum StraySparkSection {
  overview('Overview', Icons.dashboard_outlined),
  volunteers('Volunteers', Icons.volunteer_activism_outlined),
  feedingPoints('Feeding points', Icons.place_outlined),
  schedules('Schedules', Icons.calendar_month_outlined),
  duties('Duties', Icons.assignment_outlined),
  supplies('Supplies', Icons.inventory_2_outlined),
  history('Visit history', Icons.history_outlined);

  const StraySparkSection(this.label, this.icon);

  final String label;
  final IconData icon;
}
