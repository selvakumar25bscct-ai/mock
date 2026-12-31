import 'package:material_ui/material_ui.dart';

import '../models/strayspark_section.dart';
import '../providers/strayspark_state.dart';
import '../screens/feeding_point_profile_screen.dart';
import '../screens/management_screen.dart';
import '../screens/duty_assignment_screen.dart';
import '../screens/history_screen.dart';
import '../screens/schedule_profile_screen.dart';
import '../screens/supply_profile_screen.dart';
import '../screens/volunteer_profile_screen.dart';
import '../widgets/reusable_cards.dart';

/// Centralized named route constants for all current and planned screens.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String overview = '/';
  static const String volunteers = '/volunteers';
  static const String volunteerProfile = '/volunteers/profile';
  static const String feedingPoints = '/feeding-points';
  static const String feedingPointProfile = '/feeding-points/profile';
  static const String schedules = '/schedules';
  static const String duties = '/duties';
  static const String supplies = '/supplies';
  static const String supplyProfile = '/supplies/profile';
  static const String scheduleProfile = '/schedules/profile';
  static const String dutyAssignment = '/duties/assign';
  static const String history = '/history';

  static String routeForSection(StraySparkSection section) {
    return switch (section) {
      StraySparkSection.overview => overview,
      StraySparkSection.volunteers => volunteers,
      StraySparkSection.feedingPoints => feedingPoints,
      StraySparkSection.schedules => schedules,
      StraySparkSection.duties => duties,
      StraySparkSection.supplies => supplies,
      StraySparkSection.history => history,
    };
  }

  static StraySparkSection? sectionForRoute(String? name) {
    return switch (name) {
      overview => StraySparkSection.overview,
      volunteers => StraySparkSection.volunteers,
      feedingPoints => StraySparkSection.feedingPoints,
      schedules => StraySparkSection.schedules,
      duties => StraySparkSection.duties,
      supplies => StraySparkSection.supplies,
      history => StraySparkSection.history,
      _ => null,
    };
  }
}

typedef RouteScreenBuilder = Widget Function(
  BuildContext context,
  StraySparkState state,
  Object? arguments,
);

/// Extensible route registry that connects planned screens as they become available.
abstract final class AppRouter {
  /// Register custom or detail screens here as they are implemented.
  static final Map<String, RouteScreenBuilder> _customBuilders = {
    AppRoutes.volunteerProfile: (context, state, arguments) {
      final volunteerId = arguments is int ? arguments : -1;
      return VolunteerProfileScreen(state: state, volunteerId: volunteerId);
    },
    AppRoutes.feedingPointProfile: (context, state, arguments) {
      final pointId = arguments is int ? arguments : -1;
      return FeedingPointProfileScreen(
        state: state,
        feedingPointId: pointId,
      );
    },
    AppRoutes.supplyProfile: (context, state, arguments) {
      final supplyId = arguments is int ? arguments : -1;
      return SupplyProfileScreen(state: state, supplyId: supplyId);
    },
    AppRoutes.scheduleProfile: (context, state, arguments) {
      final scheduleId = arguments is int ? arguments : -1;
      return ScheduleProfileScreen(state: state, scheduleId: scheduleId);
    },
    AppRoutes.dutyAssignment: (context, state, arguments) {
      return DutyAssignmentScreen(state: state);
    },
    AppRoutes.history: (context, state, arguments) {
      return HistoryScreen(state: state);
    },
  };

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    StraySparkState state,
  ) {
    final customBuilder = _customBuilders[settings.name];
    if (customBuilder != null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (context) => customBuilder(context, state, settings.arguments),
      );
    }

    final section = AppRoutes.sectionForRoute(settings.name);
    if (section != null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(section.label)),
          body: ManagementScreen(state: state, section: section),
        ),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Coming soon')),
        body: EmptyStateView(
          icon: Icons.route_outlined,
          title: 'Screen not connected yet',
          message: 'Route "${settings.name ?? ''}" is reserved for an upcoming screen.',
          actionLabel: 'Go back',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}
